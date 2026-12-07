import 'package:flutter/material.dart';
import '../data/adhkar_data.dart';
import '../services/notification_service.dart';

class AdhkarQaidaScreen extends StatefulWidget {
  const AdhkarQaidaScreen({super.key});

  @override
  State<AdhkarQaidaScreen> createState() => _AdhkarQaidaScreenState();
}

class _AdhkarQaidaScreenState extends State<AdhkarQaidaScreen> {
  int _section = 0; // 0: صباح، 1: مساء، 2: نوم، 3: القاعدة النورانية

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              _tabBtn(0, 'أذكار الصباح', Icons.wb_sunny, Colors.orange),
              const SizedBox(width: 8),
              _tabBtn(1, 'أذكار المساء', Icons.nights_stay, Colors.indigo),
              const SizedBox(width: 8),
              _tabBtn(2, 'أذكار النوم', Icons.bedtime, Colors.teal),
              const SizedBox(width: 8),
              _tabBtn(3, 'القاعدة النورانية', Icons.abc, const Color(0xFF075E54)),
            ],
          ),
        ),
        Expanded(
          child: _section == 3 ? _buildQaidaGrid() : _buildAdhkarList(),
        ),
      ],
    );
  }

  Widget _tabBtn(int idx, String label, IconData icon, Color color) {
    final active = _section == idx;
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: active ? color : Colors.grey.shade200,
        foregroundColor: active ? Colors.white : Colors.black87,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      onPressed: () => setState(() => _section = idx),
      icon: Icon(icon),
      label: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildAdhkarList() {
    final list = _section == 0
        ? kMorningAdhkar
        : (_section == 1 ? kEveningAdhkar : kSleepAdhkar);

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final d = list[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      d.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF075E54),
                      ),
                    ),
                    Chip(label: Text(d.repeat)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  d.text,
                  style: const TextStyle(fontSize: 19, height: 1.7),
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF25D366),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => NotificationService.speakArabic(d.text),
                  icon: const Icon(Icons.volume_up, size: 26),
                  label: const Text('استماع للذكر', style: TextStyle(fontSize: 16)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildQaidaGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
      ),
      itemCount: kQaidaLetters.length,
      itemBuilder: (context, index) {
        final item = kQaidaLetters[index];
        return ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFDCF8C6),
            foregroundColor: const Color(0xFF075E54),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: () => NotificationService.speakArabic(item['name']!),
          child: Text(
            item['letter']!,
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
          ),
        );
      },
    );
  }
}
