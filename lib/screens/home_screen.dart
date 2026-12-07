import 'package:flutter/material.dart';
import '../data/reciters_data.dart';
import '../data/surahs_data.dart';
import '../models/surah_info.dart';
import '../services/app_settings_service.dart';
import '../widgets/surah_avatar.dart';
import 'adhkar_qaida_screen.dart';
import 'settings_screen.dart';
import 'statuses_screen.dart';
import 'surah_chat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  String _selectedReciterId = kReciters.first.id;
  String _searchQuery = '';

  ReciterInfo get _currentReciter =>
      kReciters.firstWhere((r) => r.id == _selectedReciterId, orElse: () => kReciters.first);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final filteredSurahs = kSurahs.where((s) {
      if (_searchQuery.isEmpty) return true;
      return s.name.contains(_searchQuery) || s.number.toString() == _searchQuery;
    }).toList();

    final pages = [
      // 1. السور
      Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'ابحث برقم السورة أو اسمها...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                filled: true,
                fillColor: isDark ? const Color(0xFF1F2C34) : Colors.grey.shade100,
              ),
              onChanged: (v) => setState(() => _searchQuery = v.trim()),
            ),
          ),
          Expanded(
            child: ValueListenableBuilder<Map<String, dynamic>?>(
              valueListenable: AppSettingsService.lastReadNotifier,
              builder: (_, lastRead, __) {
                final hasPinned = lastRead != null && _searchQuery.isEmpty;
                final totalCount = filteredSurahs.length + (hasPinned ? 1 : 0);

                return ListView.separated(
                  itemCount: totalCount,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    if (hasPinned && index == 0) {
                      final lastNum = lastRead['surah'] as int;
                      final lastAyah = lastRead['ayah'] as int;
                      final surah = kSurahs.firstWhere(
                        (s) => s.number == lastNum,
                        orElse: () => kSurahs.first,
                      );
                      return ListTile(
                        tileColor: isDark ? const Color(0xFF182229) : const Color(0xFFE8F5E9),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        leading: const CircleAvatar(
                          radius: 26,
                          backgroundColor: Color(0xFF25D366),
                          child: Icon(Icons.push_pin, color: Colors.white, size: 28),
                        ),
                        title: const Text(
                          'كمّل من وين وقفت',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          'سورة ${surah.name} • آية $lastAyah',
                          style: const TextStyle(fontSize: 15),
                        ),
                        trailing: const Icon(Icons.play_arrow, color: Color(0xFF25D366), size: 32),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SurahChatScreen(
                                surah: surah,
                                initialReciter: _currentReciter,
                                initialAyah: lastAyah,
                              ),
                            ),
                          );
                        },
                      );
                    }

                    final surah = filteredSurahs[hasPinned ? index - 1 : index];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      leading: SurahAvatar(surah: surah, radius: 26),
                      title: Text(
                        '${surah.number}. سورة ${surah.name}',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        'عدد الآيات: ${surah.ayahCount} • ${surah.hint}',
                        style: TextStyle(
                          fontSize: 15,
                          color: isDark ? Colors.white60 : Colors.black54,
                        ),
                      ),
                      trailing: const Icon(Icons.volume_up, color: Color(0xFF25D366), size: 28),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SurahChatScreen(
                              surah: surah,
                              initialReciter: _currentReciter,
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      // 2. الحالات
      const StatusesScreen(),
      // 3. الأذكار والقاعدة
      const AdhkarQaidaScreen(),
      // 4. الأذان والإعدادات
      SettingsScreen(
        selectedReciterId: _selectedReciterId,
        onReciterChanged: (id) => setState(() => _selectedReciterId = id),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1F2C34) : const Color(0xFF075E54),
        foregroundColor: Colors.white,
        title: const Text(
          'رتّل',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
        ),
        actions: [
          ValueListenableBuilder<bool>(
            valueListenable: AppSettingsService.darkModeNotifier,
            builder: (_, dark, __) => IconButton(
              icon: Icon(dark ? Icons.light_mode : Icons.dark_mode),
              onPressed: () => AppSettingsService.setDarkMode(!dark),
            ),
          ),
        ],
      ),
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (idx) => setState(() => _currentIndex = idx),
        type: BottomNavigationBarType.fixed,
        backgroundColor: isDark ? const Color(0xFF1F2C34) : Colors.white,
        selectedItemColor: const Color(0xFF25D366),
        unselectedItemColor: isDark ? Colors.white60 : Colors.black54,
        selectedFontSize: 15,
        unselectedFontSize: 14,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.chat, size: 28), label: 'السور'),
          BottomNavigationBarItem(icon: Icon(Icons.amp_stories, size: 28), label: 'الحالات'),
          BottomNavigationBarItem(icon: Icon(Icons.menu_book, size: 28), label: 'الأذكار'),
          BottomNavigationBarItem(icon: Icon(Icons.mosque, size: 28), label: 'الأذان'),
        ],
      ),
    );
  }
}
