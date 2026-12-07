import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../services/notification_service.dart';

class StatusesScreen extends StatelessWidget {
  const StatusesScreen({super.key});

  static const List<Map<String, dynamic>> _statuses = [
    {
      'title': 'دعاء الصباح المبارك',
      'text': 'اللهم إنا نسألك خير هذا اليوم فتحه ونصره ونوره وبركته وهداه.',
      'color': Color(0xFF075E54),
      'icon': Icons.wb_sunny,
    },
    {
      'title': 'سورة التين والزيتون',
      'text': 'والتين والزيتون • وطور سينين • وهذا البلد الأمين • لقد خلقنا الإنسان في أحسن تقويم.',
      'color': Color(0xFF2E7D32),
      'icon': Icons.eco,
    },
    {
      'title': 'صدقة جارية عن الوالدين',
      'text': 'رب اغفر لي ولوالدي وارحمهما كما ربياني صغيرا.',
      'color': Color(0xFF1565C0),
      'icon': Icons.favorite,
    },
    {
      'title': 'الصلاة على النبي ﷺ',
      'text': 'اللهم صل وسلم وبارك على نبينا محمد وعلى آله وصحبه أجمعين.',
      'color': Color(0xFF6A1B9A),
      'icon': Icons.mosque,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _statuses.length,
      itemBuilder: (context, index) {
        final item = _statuses[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: item['color'] as Color,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(item['icon'] as IconData, color: Colors.white, size: 30),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item['title'] as String,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  item['text'] as String,
                  style: const TextStyle(color: Colors.white, fontSize: 18, height: 1.6),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white24,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => NotificationService.speakArabic(item['text'] as String),
                      icon: const Icon(Icons.volume_up),
                      label: const Text('استماع'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF25D366),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => Share.share(item['text'] as String),
                      icon: const Icon(Icons.share),
                      label: const Text('مشاركة للواتساب'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
