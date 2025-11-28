import 'package:flutter/material.dart';
import 'ar_measure_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // bg-background-light
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 상단 여백 확보를 위한 빈 공간
              const Spacer(flex: 1),

              // 중앙 콘텐츠 영역
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 로고 이미지 (HTML의 img 태그 대응)
                  Container(
                    margin: const EdgeInsets.only(bottom: 32),
                    width: 128, // w-32 (32 * 4 = 128px)
                    height: 128, // h-32
                    child: Image.asset(
                      'assets/images/dog.png',
                      fit: BoxFit.contain,
                    ),
                  ),

                  // 메인 타이틀 (HTML의 h1 태그 대응)
                  const Text(
                    "멍스텝에 오신 것을\n환영합니다!",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28, // text-3xl
                      fontWeight: FontWeight.bold, // font-bold
                      color: Color(0xFF1F2937), // text-light
                      height: 1.2, // leading-tight
                      letterSpacing: -0.5, // tracking-tight
                    ),
                  ),

                  const SizedBox(height: 16), // mt-2 대응 (약간 더 넉넉하게)
                  // 서브 타이틀 (HTML의 p 태그 대응)
                  const Text(
                    "AR 기능으로 정확하게 측정하고\n우리 아이에게 꼭 맞는 보조기구를 찾아보세요.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16, // text-base
                      color: Color(0xFF6B7280), // text-secondary-light
                      height: 1.5,
                    ),
                  ),
                ],
              ),

              const Spacer(flex: 2), // 하단 여백 확보
              // 하단 버튼 영역
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(bottom: 24),
                child: ElevatedButton(
                  onPressed: () {
                    // 버튼을 누르면 AR 측정 화면으로 이동
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ARMeasureScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4F46E5), // bg-primary
                    foregroundColor: Colors.white, // text-white
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                    ), // h-14 대응
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12), // rounded-xl
                    ),
                    elevation: 0,
                    textStyle: const TextStyle(
                      fontSize: 18, // text-lg
                      fontWeight: FontWeight.bold, // font-bold
                    ),
                  ),
                  child: const Text("AR 측정 시작"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
