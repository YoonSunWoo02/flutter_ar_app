import 'dart:async';
import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart' as vector;

// AR 플러그인 관련 import
import 'package:ar_flutter_plugin_2/ar_flutter_plugin.dart';
import 'package:ar_flutter_plugin_2/datatypes/config_planedetection.dart';
import 'package:ar_flutter_plugin_2/datatypes/hittest_result_types.dart';
import 'package:ar_flutter_plugin_2/datatypes/node_types.dart';
import 'package:ar_flutter_plugin_2/managers/ar_anchor_manager.dart';
import 'package:ar_flutter_plugin_2/managers/ar_location_manager.dart';
import 'package:ar_flutter_plugin_2/managers/ar_object_manager.dart';
import 'package:ar_flutter_plugin_2/managers/ar_session_manager.dart';
import 'package:ar_flutter_plugin_2/models/ar_hittest_result.dart';
import 'package:ar_flutter_plugin_2/models/ar_node.dart';

import 'recommendation_screen.dart';

class ARMeasureScreen extends StatefulWidget {
  const ARMeasureScreen({super.key});

  @override
  State<ARMeasureScreen> createState() => _ARMeasureScreenState();
}

class _ARMeasureScreenState extends State<ARMeasureScreen> {
  // --- AR 관련 변수 ---
  late ARSessionManager arSessionManager;
  late ARObjectManager arObjectManager;
  late ARAnchorManager arAnchorManager;

  final List<ARNode> _nodes = [];
  final List<vector.Vector3> _points = [];

  // --- 상태 관리 변수 ---
  bool _isMeasuring = false;
  double _measurementProgress = 0.0;
  Timer? _measurementTimer;
  double _finalDistanceCm = 0.0;
  bool _measurementFinished = false; // 측정 완료 여부

  // 💡 [추가] 바텀 시트 제어를 위한 컨트롤러
  final DraggableScrollableController _sheetController =
      DraggableScrollableController();

  // --- 디자인 컬러 상수 ---
  final Color _primaryColor = const Color(0xFFFF764C);
  final Color _darkBg = const Color(0xFF102216); // #102216

  @override
  void dispose() {
    _measurementTimer?.cancel();
    _sheetController.dispose(); // 컨트롤러 해제
    arSessionManager.dispose();
    super.dispose();
  }

  void _resetMeasurement() {
    for (var node in _nodes) {
      arObjectManager.removeNode(node);
    }
    _nodes.clear();
    _points.clear();
    setState(() {
      _measurementFinished = false;
      _finalDistanceCm = 0.0;
      _isMeasuring = false;
      _measurementProgress = 0.0;
    });
    // 리셋 시 바텀 시트 내리기
    _sheetController.animateTo(
      0.15, // 최소 높이로 이동
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // AR 배경
      body: Stack(
        children: [
          // 1. AR View (가장 뒤)
          Listener(
            onPointerDown: (event) {
              // 터치 시 별도의 UI 피드백이 필요하면 여기에 작성
            },
            child: ARView(
              onARViewCreated: onARViewCreated,
              planeDetectionConfig: PlaneDetectionConfig.horizontal,
            ),
          ),

          // 2. 중앙 측정 가이드 (선 제거 및 이미지 주석 추가)
          Center(
            child: IgnorePointer(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 💡 [수정] 수직 캘리퍼스 가이드를 제거하고,
                  // 나중에 이미지를 넣을 수 있도록 주석으로 처리했습니다.
                  SizedBox(
                    height: 256, // h-64 equivalent
                    width: 256, // 이미지에 맞게 너비 조정 필요
                    child: Center(
                      // 💡 [주석] 여기에 나중에 이미지를 넣으세요.
                      // child: Image.asset('assets/images/guide_overlay.png', fit: BoxFit.contain),
                      child: Container(), // 이미지가 없을 때를 위한 빈 컨테이너
                    ),
                  ),
                  const SizedBox(height: 16),
                  // 측정값 라벨
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      "${_finalDistanceCm.toStringAsFixed(1)} cm",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 3. 상단 네비게이션 바
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // 닫기 버튼
                    _buildCircleButton(
                      icon: Icons.close,
                      onTap: () => Navigator.pop(context),
                    ),
                    // 타이틀
                    const Text(
                      "다리 길이 측정",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    // 리셋 버튼
                    _buildCircleButton(
                      icon: Icons.refresh,
                      onTap: _resetMeasurement,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 4. [수정] 바텀 네비게이션 바 (DraggableScrollableSheet)
          // 아래로 내리면 "측정하기"만 보이고, 올리면 버튼이 보임
          DraggableScrollableSheet(
            controller: _sheetController,
            initialChildSize: 0.18, // 처음에는 작게 시작 (약간 내린 상태)
            minChildSize: 0.15, // 최소 높이 (타이틀만 보임)
            // 💡 [수정] 측정 중일 때는(false) 높이를 0.25로 제한하여 많이 올라가지 않게 함.
            // 측정이 끝나면(true) 0.4까지 늘어나서 버튼을 보여줌.
            maxChildSize: _measurementFinished ? 0.4 : 0.25,
            builder: (BuildContext context, ScrollController scrollController) {
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  controller: scrollController,
                  physics: const ClampingScrollPhysics(), // 탄성 제거
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // 드래그 핸들 (회색 바)
                        Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 20),
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        // 타이틀
                        Text(
                          _measurementFinished ? "측정 완료" : "측정하기",
                          style: TextStyle(
                            color: _darkBg,
                            fontSize: 24, // 크기 약간 조절
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        // 안내 문구
                        Text(
                          _points.isEmpty
                              ? "카메라를 바닥과 평행하게 유지하고,\n화면을 탭하여 첫 번째 점을 찍으세요."
                              : (_points.length == 1
                                    ? "강아지 다리의 끝 지점을 탭하세요."
                                    : "측정이 완료되었습니다.\n버튼을 눌러 결과를 확인하세요."),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _darkBg.withOpacity(0.7),
                            fontSize: 15,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 32), // 간격 확보
                        // 측정 확인 버튼 (측정 완료 시에만 활성화/강조)
                        AnimatedOpacity(
                          opacity: _measurementFinished ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 300),
                          child: SizedBox(
                            width: double.infinity,
                            height: 56, // h-14
                            child: ElevatedButton(
                              onPressed: _measurementFinished
                                  ? () {
                                      // 측정 완료 시 추천 화면으로 이동
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              RecommendationScreen(
                                                measuredValue: _finalDistanceCm,
                                              ),
                                        ),
                                      );
                                    }
                                  : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _primaryColor, // #FF764C
                                foregroundColor: _darkBg,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                                // 비활성화 상태 스타일 (투명하게 처리하여 안보이게)
                                disabledBackgroundColor: Colors.transparent,
                                disabledForegroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                              ),
                              child: const Text("측정 확인"),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          // 5. 로딩 인디케이터 (측정 계산 중일 때)
          if (_isMeasuring)
            Positioned.fill(
              child: Container(
                color: Colors.black54,
                child: Center(
                  child: CircularProgressIndicator(color: _primaryColor),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // --- 위젯 빌더 헬퍼 함수들 ---

  Widget _buildCircleButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.2),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }

  // --- AR 로직 (기존 유지) ---

  void onARViewCreated(
    ARSessionManager arSessionManager,
    ARObjectManager arObjectManager,
    ARAnchorManager arAnchorManager,
    ARLocationManager arLocationManager,
  ) {
    this.arSessionManager = arSessionManager;
    this.arObjectManager = arObjectManager;
    this.arAnchorManager = arAnchorManager;

    this.arSessionManager.onPlaneOrPointTap = _onPlaneOrPointTap;
    // this.arSessionManager.onPlaneDetected = _onPlaneDetected; // 필요시 활성화

    this.arSessionManager.onInitialize(
      showFeaturePoints: true,
      showPlanes: true,
      handleTaps: true,
    );
  }

  Future<void> _onPlaneOrPointTap(List<ARHitTestResult> hits) async {
    if (_isMeasuring) return;
    if (hits.isEmpty) return;
    final hit = hits.first;

    // 점이 2개 이상이면 초기화 후 새로 시작
    if (_points.length >= 2) {
      _resetMeasurement();
    }

    final point = vector.Vector3(
      hit.worldTransform.getColumn(3).x,
      hit.worldTransform.getColumn(3).y,
      hit.worldTransform.getColumn(3).z,
    );

    // 3D 노드 생성 (Sphere.glb 사용)
    final node = ARNode(
      type: NodeType.localGLTF2,
      uri: "assets/models/sphere.glb",
      scale: vector.Vector3(0.02, 0.02, 0.02),
      transformation: hit.worldTransform,
    );

    final success = await arObjectManager.addNode(node);

    if (success ?? false) {
      _points.add(point);
      _nodes.add(node);
      setState(() {}); // 화면 갱신
    }

    // 두 번째 점이 찍히면 거리 계산
    if (_points.length == 2) {
      setState(() {
        _isMeasuring = true;
      });

      // 측정 애니메이션 시뮬레이션
      const duration = Duration(milliseconds: 50);
      const totalSteps = 20; // 1초
      int currentStep = 0;

      _measurementTimer = Timer.periodic(duration, (timer) {
        currentStep++;
        setState(() {
          _measurementProgress = currentStep / totalSteps;
        });

        if (currentStep >= totalSteps) {
          timer.cancel();
          final distance = _points[0].distanceTo(_points[1]);
          setState(() {
            _isMeasuring = false;
            _measurementProgress = 0.0;
            _finalDistanceCm = distance * 100;
            _measurementFinished = true; // 완료 상태 설정
          });

          // 💡 [추가] 측정이 완료되면 바텀 시트를 위로 올림
          _sheetController.animateTo(
            0.4, // 버튼이 보이는 높이까지 올림
            duration: const Duration(milliseconds: 500),
            curve: Curves.elasticOut, // 통통 튀는 효과
          );
        }
      });
    }
  }
}
