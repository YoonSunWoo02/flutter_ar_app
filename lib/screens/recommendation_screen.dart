import 'package:flutter/material.dart';

class RecommendationScreen extends StatelessWidget {
  final double measuredValue; // 이전 화면에서 전달받은 측정값

  const RecommendationScreen({super.key, required this.measuredValue});

  @override
  Widget build(BuildContext context) {
    // HTML 디자인에 사용된 색상 정의
    final bgLight = const Color(0xFFF8F9FA);
    final textHeading = const Color(0xFF333333);
    final textBody = const Color(0xFF555555);
    final cardColor = Colors.white;

    return Scaffold(
      backgroundColor: bgLight,
      appBar: AppBar(
        backgroundColor: bgLight.withOpacity(0.8),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: textHeading),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "버디를 위한 추천",
          style: TextStyle(
            color: textHeading,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 1. 측정값 표시 카드
            Container(
              margin: const EdgeInsets.only(bottom: 24),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.withOpacity(0.2)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "뒷다리 측정값",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: textBody,
                    ),
                  ),
                  Text(
                    "${measuredValue.toStringAsFixed(2)} cm",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: textHeading,
                    ),
                  ),
                ],
              ),
            ),

            // 2. 추천 상품 리스트
            Column(
              children: [
                _buildProductCard(
                  imageUrl:
                      "https://lh3.googleusercontent.com/aida-public/AB6AXuD5MeTtCeqXpYtEwuuA6tRi9uGc_WQjNAdYCIAArq79qEvMsQtEkFfTJyKHO2E7D8_v-qPH072GzizrPxSaWMNpL8gTUVejzO5mGrDOkErZJWnL76ni8lkYuWoIu5CzgQpf1ZcQxJByk8HBWz1rewy4X-sZcNidMSWY0tcD_wrD1rCc2o_BZUrfXloTyuUHnhHneNurOUO3PfZzEkJtq9x1FkiT0bzMATzkmSMgaPP85PrwixmdTwnLhHptXvYM2J7WocQ2QIQcXw",
                  title: "십자인대 케어 보조기",
                  description: "ACL/CCL 부상이 있는 강아지를 위한 지지력 및 안정성 제공.",
                  tags: ["경량", "방수"],
                  tagColors: [const Color(0xFF4A90E2), const Color(0xFF50E3C2)],
                ),
                const SizedBox(height: 16),
                _buildProductCard(
                  imageUrl:
                      "https://lh3.googleusercontent.com/aida-public/AB6AXuAXkjuJU1FtdSV8gmP6n6FjkPOgZTtm7dMgzixOhagNzaYy8PfCqzolrzwQtpjhxgCOJ0_NSMndEvLEebwYVuZXqBHSy8l944pcNZWqV027D8INK_Hjhtl_xQ4zN7j9-5yNg6iO6S82NnGHCu7O16aocQifdvtCtiIvp1xlfoAtph0twk1NWKuZogWzBxR_zAgKdRY5X__ooOVSx4WOpACHUB9aN5LJve3SHHqRFtkpgy0d-jLQjOSwqiReXWClzq9PTxRJyjTZgA",
                  title: "반려견 이동 휠체어",
                  description: "이동에 문제가 있는 강아지의 뒷다리를 지지합니다.",
                  tags: ["모든 지형", "맞춤 제작"],
                  tagColors: [const Color(0xFFF5A623), const Color(0xFF4A90E2)],
                ),
                const SizedBox(height: 16),
                _buildProductCard(
                  imageUrl:
                      "https://lh3.googleusercontent.com/aida-public/AB6AXuD3NMhm_-ntp8Th1T3GA1-FjNrhj5ZoWqMvEC20Ia862bZHPSyo98biDJPJiZV8M8taU-iXffVgQzW6d8tUuz8uv2287kuLS4gkxSWECNYRt4lNo6IEPunjZgUyxeMcwUCB1HlX_IbitvsyDYIbnmrrV1w4vKcKshuOZrX3LBKsdVFuSI5MQHW8_B90ow0YRJKr_6QwFD1c7lmr-chsD1YRRyWd-Nder6AAKSEUk6hA7MhN9Xqwn-kGhCbd-Vo_saW1TPJ-2_-y3A",
                  title: "전신 리프트 하네스",
                  description: "다리가 약한 강아지를 들어 올리고 지지하는 데 도움을 줍니다.",
                  tags: ["패딩 처리", "조절 가능"],
                  tagColors: [const Color(0xFF50E3C2), const Color(0xFF4A90E2)],
                ),
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard({
    required String imageUrl,
    required String title,
    required String description,
    required List<String> tags,
    required List<Color> tagColors,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // 상품 이미지
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Colors.grey[100],
              image: DecorationImage(
                image: NetworkImage(imageUrl),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 16),
          // 상품 정보
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF333333),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF555555),
                    height: 1.4,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: List.generate(tags.length, (index) {
                    return Container(
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: tagColors[index].withOpacity(0.1),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        tags[index],
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: tagColors[index],
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
          // 화살표 아이콘
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }
}
