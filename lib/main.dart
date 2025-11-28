import 'dart:async';

import 'package:flutter/material.dart';
// 3D 벡터 및 행렬 계산을 위한 라이브러리입니다.
import 'package:vector_math/vector_math_64.dart' as vector;

// --- 요청하신 import 목록 ---
import 'package:ar_flutter_plugin_2/ar_flutter_plugin.dart';
// 데이터 타입 관련 클래스들
import 'package:ar_flutter_plugin_2/datatypes/anchor_types.dart';
import 'package:ar_flutter_plugin_2/datatypes/config_planedetection.dart';
import 'package:ar_flutter_plugin_2/datatypes/hittest_result_types.dart';
import 'package:ar_flutter_plugin_2/datatypes/node_types.dart';
// 관리자(Manager) 클래스들
import 'package:ar_flutter_plugin_2/managers/ar_anchor_manager.dart';
import 'package:ar_flutter_plugin_2/managers/ar_location_manager.dart';
import 'package:ar_flutter_plugin_2/managers/ar_object_manager.dart';
import 'package:ar_flutter_plugin_2/managers/ar_session_manager.dart';
// 데이터 모델 클래스들
import 'package:ar_flutter_plugin_2/models/ar_anchor.dart';
import 'package:ar_flutter_plugin_2/models/ar_hittest_result.dart';
import 'package:ar_flutter_plugin_2/models/ar_node.dart';
// 유틸리티 및 위젯 클래스들
import 'package:ar_flutter_plugin_2/utils/json_converters.dart';
import 'package:ar_flutter_plugin_2/widgets/ar_view.dart';
// --- 여기까지 ---

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(title: 'AR Measure App', home: ARMeasureScreen());
  }
}

class ARMeasureScreen extends StatefulWidget {
  const ARMeasureScreen({super.key});

  @override
  State<ARMeasureScreen> createState() => _ARMeasureScreenState();
}

class _ARMeasureScreenState extends State<ARMeasureScreen> {
  // AR 세션, 객체, 앵커를 관리하는 매니저들을 선언합니다.
  late ARSessionManager arSessionManager;
  late ARObjectManager arObjectManager;
  late ARAnchorManager arAnchorManager;

  // 탭으로 생성된 노드(점)와 그 좌표를 관리하기 위한 리스트입니다.
  final List<ARNode> _nodes = [];
  final List<vector.Vector3> _points = [];

  // 사용자 안내 및 결과 표시를 위한 메시지 변수입니다.
  String _message = "카메라로 주변을 비춰 바닥을 인식하세요.";

  // 측정 진행 상태를 관리하기 위한 변수들입니다.
  bool _isMeasuring = false;
  double _measurementProgress = 0.0;
  Timer? _measurementTimer;

  // --- 💡 [새로 추가된 변수] 탭 피드백 관련 변수 ---
  Offset? _tapPosition; // 탭한 위치의 화면 (x, y) 좌표
  bool _isTapIndicatorVisible = false; // 탭 피드백 원이 보이는지 여부
  Timer? _tapIndicatorTimer; // 탭 피드백을 숨기기 위한 타이머
  // ------------------------------------------

  @override
  void dispose() {
    // 화면이 종료될 때 타이머와 AR 세션 리소스를 정리합니다.
    _measurementTimer?.cancel();
    _tapIndicatorTimer?.cancel(); // 탭 타이머도 정리
    arSessionManager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AR 길이 측정기')),
      body: Stack(
        children: [
          // --- 💡 [수정된 부분] 💡 ---
          // ARView를 GestureDetector로 감싸서 탭 이벤트를 감지합니다.
          GestureDetector(
            // 💡 탭 이벤트가 ARView로 통과(pass-through)되도록 설정합니다.
            behavior: HitTestBehavior.translucent,
            onTapDown: (details) {
              // 탭이 시작될 때 (손가락이 닿았을 때)
              _tapIndicatorTimer?.cancel(); // 이전 페이드아웃 타이머가 있다면 취소
              setState(() {
                _tapPosition = details.localPosition; // 탭한 위치(로컬 좌표) 저장
                _isTapIndicatorVisible = true; // 원을 표시
              });
            },
            onTapUp: (details) {
              // 탭이 끝났을 때 (손가락이 떨어졌을 때)
              _tapIndicatorTimer = Timer(const Duration(milliseconds: 150), () {
                setState(() {
                  _isTapIndicatorVisible = false; // 150ms 후에 원을 숨김
                });
              });
            },
            onTapCancel: () {
              // 탭이 취소되었을 때 (드래그 등)
              _tapIndicatorTimer = Timer(const Duration(milliseconds: 150), () {
                setState(() {
                  _isTapIndicatorVisible = false;
                });
              });
            },
            child: ARView(
              onARViewCreated: onARViewCreated,
              // 수평면만 인식하도록 설정하여 안정성을 높입니다.
              planeDetectionConfig: PlaneDetectionConfig.horizontal,
            ),
          ),
          // --------------------------

          // 안내 메시지를 화면 하단에 표시합니다.
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 8.0,
                  horizontal: 16.0,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          ),

          // --- 💡 [새로 추가된 위젯] 💡 ---
          // 탭 피드백(하얀 원)을 표시하는 위젯
          if (_tapPosition != null)
            Positioned(
              // 50x50 크기의 원을 탭한 위치의 중앙에 맞추기 위해 25씩 뺌
              left: _tapPosition!.dx - 25,
              top: _tapPosition!.dy - 25,
              child: AnimatedOpacity(
                // _isTapIndicatorVisible 값에 따라 투명도가 1.0 또는 0.0으로 바뀜
                opacity: _isTapIndicatorVisible ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 150), // 150ms 동안 사라짐
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withOpacity(0.8),
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),
          // --------------------------

          // 측정 진행률을 표시하는 위젯 (isMeasuring이 true일 때만 보임)
          if (_isMeasuring)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.5),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: _measurementProgress,
                        strokeWidth: 6,
                        backgroundColor: Colors.white54,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        '측정 중... ${(_measurementProgress * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ARView가 생성될 때 호출되는 함수입니다.
  void onARViewCreated(
    ARSessionManager arSessionManager,
    ARObjectManager arObjectManager,
    ARAnchorManager arAnchorManager,
    ARLocationManager arLocationManager,
  ) {
    // 전달받은 매니저들을 클래스 변수에 할당합니다.
    this.arSessionManager = arSessionManager;
    this.arObjectManager = arObjectManager;
    this.arAnchorManager = arAnchorManager;

    // 탭 이벤트와 평면 인식 이벤트를 처리할 함수를 등록합니다.
    this.arSessionManager.onPlaneOrPointTap = _onPlaneOrPointTap;
    this.arSessionManager.onPlaneDetected = _onPlaneDetected;

    // AR 세션을 초기화하고 시각적 피드백을 활성화합니다.
    this.arSessionManager.onInitialize(
      showFeaturePoints: true, // 특징점(하얀 점) 표시 활성화
      showPlanes: true, // 인식된 평면(격자 무늬) 표시 활성화
      handleTaps: true, // 탭 처리 활성화 (이미 onPlaneOrPointTap으로 설정함)
    );
  }

  // 평면이 처음 인식되었을 때 호출되는 함수입니다.
  void _onPlaneDetected(int planeCount) {
    // [디버깅] 평면 감지 이벤트가 호출될 때마다 로그를 출력합니다.
    print("평면 감지됨! 현재 인식된 평면 개수: $planeCount");

    // 평면이 1개 이상 감지되었고, 메시지가 초기 상태일 때만 업데이트합니다.
    if (planeCount > 0 && _message == "카메라로 주변을 비춰 바닥을 인식하세요.") {
      setState(() {
        _message = "평면이 인식되었습니다.\n측정할 두 지점을 탭하세요.";
      });
    }
  }

  // 사용자가 인식된 평면이나 점을 탭했을 때 호출되는 핵심 함수입니다.
  Future<void> _onPlaneOrPointTap(List<ARHitTestResult> hits) async {
    // --- 💡 [디버깅 로그 추가] 💡 ---
    print("AR 탭 감지됨! hits 개수: ${hits.length}");
    // --------------------------

    // 측정 중일 때는 탭 이벤트를 무시합니다.
    if (_isMeasuring) {
      print("[디버깅] 측정 중이라 탭 무시됨");
      return;
    }
    // 탭한 지점이 인식된 평면 위가 아니면 아무것도 하지 않습니다.
    if (hits.isEmpty) {
      print("[디버깅] 탭한 위치가 인식된 평면이 아님 (hits.isEmpty)");
      return;
    }
    final hit = hits.first;

    // 이미 점 2개가 찍혔다면, 모든 것을 초기화하고 새로 시작합니다.
    if (_points.length >= 2) {
      _measurementTimer?.cancel();
      for (var node in _nodes) {
        arObjectManager.removeNode(node);
      }
      _nodes.clear();
      _points.clear();
      setState(() {
        _message = "측정할 두 지점을 차례대로 탭하세요.";
      });
      // 초기화 후에는 현재 탭을 처리하지 않고 종료합니다.
      return;
    }

    // 탭한 지점의 3D 월드 좌표를 추출합니다.
    final point = vector.Vector3(
      hit.worldTransform.getColumn(3).x,
      hit.worldTransform.getColumn(3).y,
      hit.worldTransform.getColumn(3).z,
    );

    print("[디버깅] 3D 구슬 노드 생성 시도 (로컬 scene.gltf 에셋 사용)..."); // 로그 메시지 수정
    // --- 💡 [수정된 부분] 💡 ---
    // 탭한 위치에 표시할 작은 구체 3D 모델(ARNode)을 생성합니다.
    // uri 경로를 새로운 파일 이름으로 수정합니다.
    final node = ARNode(
      type: NodeType.localGLTF2, // .gltf 파일에 맞는 타입
      // 💡 uri 를 "models/scene.gltf" 로 수정
      uri: "models/scene.gltf",
      scale: vector.Vector3(0.01, 0.01, 0.01),
      transformation: hit.worldTransform,
    );
    // --------------------------

    // 생성한 노드를 AR 공간에 추가합니다.
    final success = await arObjectManager.addNode(node);

    // --- 💡 [디버깅 로그 추가] 💡 ---
    print("[디버깅] arObjectManager.addNode 결과: $success");
    // --------------------------

    if (success ?? false) {
      _points.add(point);
      _nodes.add(node);
      print("[디버깅] 노드 및 포인트 추가 완료. 현재 포인트 개수: ${_points.length}");
    } else {
      print("[디버깅] 로컬 노드 추가 실패!");
      setState(() {
        _message = "노드 추가 실패.\nscene.gltf 에셋 설정을 확인하세요.";
      });
    }

    // 점의 개수에 따라 메시지를 업데이트합니다.
    if (_points.length == 1) {
      setState(() {
        _message = "두 번째 지점을 탭하세요.";
      });
    } else if (_points.length == 2) {
      // 점이 2개면 측정을 시작합니다.
      setState(() {
        _isMeasuring = true;
      });

      // 타이머를 이용해 2초 동안 측정 과정을 시뮬레이션합니다.
      const duration = Duration(milliseconds: 50);
      const totalSteps = 40; // 50ms * 40 = 2000ms = 2초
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
            _message =
                '측정 완료: ${(distance * 100).toStringAsFixed(2)} cm\n(다시 탭하여 초기화)';
          });
        }
      });
    }
  }
}
