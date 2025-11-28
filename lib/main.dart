import 'package:flutter/material.dart';
import 'screens/home_screen.dart'; // 분리된 홈 스크린 파일 임포트

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MungStep', // 앱 이름
      debugShowCheckedModeBanner: false, // 오른쪽 상단 'DEBUG' 리본 제거
      theme: ThemeData(
        // HTML 디자인의 Primary Color (#4F46E5)를 앱의 기본 색상으로 설정
        primaryColor: const Color(0xFF4F46E5),
        useMaterial3: true,
        // 한글 폰트 설정 (Noto Sans KR이 폰트 에셋에 없다면 기본 시스템 폰트로 대체됨)
        fontFamily: 'Noto Sans KR',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4F46E5),
          primary: const Color(0xFF4F46E5),
        ),
      ),
      // 앱이 실행되면 가장 먼저 HomeScreen을 보여줍니다.
      home: const HomeScreen(),
    );
  }
}
