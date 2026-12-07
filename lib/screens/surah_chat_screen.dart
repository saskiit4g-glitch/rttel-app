import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import '../data/reciters_data.dart';
import '../models/surah_info.dart';
import '../services/app_settings_service.dart';
import '../services/quran_api_service.dart';
import '../widgets/surah_avatar.dart';
import 'talqeen_call_screen.dart';

class SurahChatScreen extends StatefulWidget {
  final SurahInfo surah;
  final ReciterInfo initialReciter;
  final int initialAyah;

  const SurahChatScreen({
    super.key,
    required this.surah,
    required this.initialReciter,
    this.initialAyah = 1,
  });

  @override
  State<SurahChatScreen> createState() => _SurahChatScreenState();
}

class _SurahChatScreenState extends State<SurahChatScreen> {
  final AudioPlayer _player = AudioPlayer();
  late ReciterInfo _selectedReciter;
  List<AyahAudio> _ayahs = [];
  bool _loading = true;
  bool _hasError = false;
  bool _isPlaying = false;
  double _speed = 0.85;

  @override
  void initState() {
    super.initState();
    _selectedReciter = widget.initialReciter;
    AppSettingsService.saveLastRead(widget.surah.number, widget.initialAyah);
    _loadSurah();
    _player.playerStateStream.listen((state) {
      if (mounted) {
        setState(() => _isPlaying = state.playing);
      }
    });
  }

  Future<void> _loadSurah() async {
    setState(() {
      _loading = true;
      _hasError = false;
    });
    try {
      final ayahs = await QuranApiService.fetchSurahAyahs(
        widget.surah.number,
        _selectedReciter,
      );
      if (mounted) {
        setState(() {
          _ayahs = ayahs;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _hasError = true;
        });
      }
    }
  }

  Future<void> _togglePlayFullSurah() async {
    if (_isPlaying) {
      await _player.pause();
      return;
    }
    try {
      final url = await QuranApiService.resolveFullSurahAudioUrl(
        widget.surah.number,
        _selectedReciter,
      );
      await _player.setAudioSource(
        AudioSource.uri(
          Uri.parse(url),
          tag: MediaItem(
            id: 'surah_${widget.surah.number}_${_selectedReciter.id}',
            album: 'رتّل • القرآن الكريم',
            title: 'سورة ${widget.surah.name}',
            artist: _selectedReciter.name,
          ),
        ),
      );
      await _player.setSpeed(_speed);
      await _player.play();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر تشغيل الصوت، تأكد من اتصال الإنترنت')),
        );
      }
    }
  }

  Future<void> _changeSpeed(double newSpeed) async {
    setState(() => _speed = newSpeed);
    await _player.setSpeed(newSpeed);
  }

  void _openTalqeen() {
    if (!_selectedReciter.supportsAyahByAyah) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          duration: Duration(seconds: 4),
          content: Text(
            'ميزة التلقين آية بآية غير متوفرة بصوت هذا القارئ حالياً. اختر العفاسي أو السديس أو المنشاوي أو محمد أيوب للتلقين.',
          ),
        ),
      );
      return;
    }
    if (_ayahs.isEmpty) return;
    _player.stop();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TalqeenCallScreen(
          surah: widget.surah,
          reciter: _selectedReciter,
          ayahs: _ayahs,
          initialAyahIndex: (widget.initialAyah - 1).clamp(0, _ayahs.length - 1),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF0B141A) : const Color(0xFFECE5DD);
    final bubbleColor = isDark ? const Color(0xFF005C4B) : const Color(0xFFDCF8C6);
    final barColor = isDark ? const Color(0xFF1F2C34) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1F2C34) : const Color(0xFF075E54),
        foregroundColor: Colors.white,
        titleSpacing: 0,
        title: Row(
          children: [
            SurahAvatar(surah: widget.surah, radius: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'سورة ${widget.surah.name}',
                    style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    _selectedReciter.name,
                    style: const TextStyle(fontSize: 13, color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'مكالمة التلقين (اسمع وردد)',
            icon: Icon(
              Icons.call,
              size: 30,
              color: _selectedReciter.supportsAyahByAyah ? Colors.white : Colors.white38,
            ),
            onPressed: _openTalqeen,
          ),
        ],
      ),
      body: Column(
        children: [
          // شريط اختيار الشيخ بأزرار كبيرة
          Container(
            height: 64,
            color: barColor,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              itemCount: kReciters.length,
              itemBuilder: (context, index) {
                final r = kReciters[index];
                final isSelected = r.id == _selectedReciter.id;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: ChoiceChip(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    label: Text(r.name, style: const TextStyle(fontSize: 16)),
                    selected: isSelected,
                    selectedColor: const Color(0xFF25D366),
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : textColor,
                      fontWeight: FontWeight.bold,
                    ),
                    onSelected: (_) {
                      _player.stop();
                      setState(() => _selectedReciter = r);
                      _loadSurah();
                    },
                  ),
                );
              },
            ),
          ),

          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _hasError
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.wifi_off, size: 64, color: Colors.grey),
                              const SizedBox(height: 12),
                              Text(
                                'تعذر تحميل نص السورة
تأكد من اتصال الإنترنت وحاول مرة أخرى',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 20, color: textColor),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                height: 54,
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF25D366),
                                    foregroundColor: Colors.white,
                                  ),
                                  onPressed: _loadSurah,
                                  icon: const Icon(Icons.refresh, size: 28),
                                  label: const Text('إعادة المحاولة', style: TextStyle(fontSize: 20)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ValueListenableBuilder<double>(
                        valueListenable: AppSettingsService.fontSizeNotifier,
                        builder: (_, fontSize, __) => ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: _ayahs.length,
                          itemBuilder: (context, index) {
                            final ayah = _ayahs[index];
                            return Align(
                              alignment: Alignment.centerRight,
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: bubbleColor,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      '${ayah.text} ﴿${ayah.numberInSurah}﴾',
                                      textAlign: TextAlign.right,
                                      style: TextStyle(
                                        fontFamily: 'AmiriQuran',
                                        fontSize: fontSize,
                                        height: 1.9,
                                        color: textColor,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    if (_selectedReciter.supportsAyahByAyah && ayah.audioUrl != null)
                                      Align(
                                        alignment: Alignment.centerLeft,
                                        child: TextButton.icon(
                                          onPressed: () async {
                                            await AppSettingsService.saveLastRead(
                                              widget.surah.number,
                                              ayah.numberInSurah,
                                            );
                                            try {
                                              await _player.setAudioSource(
                                                AudioSource.uri(
                                                  Uri.parse(ayah.audioUrl!),
                                                  tag: MediaItem(
                                                    id: 'ayah_${widget.surah.number}_${ayah.numberInSurah}',
                                                    album: 'رتّل',
                                                    title: 'سورة ${widget.surah.name} - آية ${ayah.numberInSurah}',
                                                    artist: _selectedReciter.name,
                                                  ),
                                                ),
                                              );
                                              await _player.setSpeed(_speed);
                                              await _player.play();
                                            } catch (_) {}
                                          },
                                          icon: const Icon(Icons.volume_up, size: 26),
                                          label: const Text('استماع للآية', style: TextStyle(fontSize: 16)),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),

          Container(
            padding: const EdgeInsets.all(12),
            color: barColor,
            child: Column(
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('السرعة: ', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                      for (final s in [0.5, 0.75, 1.0, 1.25])
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: ChoiceChip(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            label: Text('${s}x', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                            selected: _speed == s,
                            selectedColor: const Color(0xFF075E54),
                            labelStyle: TextStyle(
                              color: _speed == s ? Colors.white : textColor,
                            ),
                            onSelected: (_) => _changeSpeed(s),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF25D366),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                    ),
                    onPressed: _togglePlayFullSurah,
                    icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow, size: 32),
                    label: Text(
                      _isPlaying ? 'إيقاف التلاوة' : 'تشغيل السورة كاملة',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
