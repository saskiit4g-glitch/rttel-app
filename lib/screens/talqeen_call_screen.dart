import 'dart:async';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import '../models/surah_info.dart';
import '../services/app_settings_service.dart';
import '../services/quran_api_service.dart';
import '../widgets/surah_avatar.dart';

class TalqeenCallScreen extends StatefulWidget {
  final SurahInfo surah;
  final ReciterInfo reciter;
  final List<AyahAudio> ayahs;
  final int initialAyahIndex;

  const TalqeenCallScreen({
    super.key,
    required this.surah,
    required this.reciter,
    required this.ayahs,
    this.initialAyahIndex = 0,
  });

  @override
  State<TalqeenCallScreen> createState() => _TalqeenCallScreenState();
}

class _TalqeenCallScreenState extends State<TalqeenCallScreen> {
  final AudioPlayer _player = AudioPlayer();
  late int _currentIndex;
  bool _hideText = false;
  bool _hasError = false;
  String _status = 'جاري تشغيل الآية...';
  Timer? _waitTimer;
  StreamSubscription<PlayerState>? _stateSub;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialAyahIndex;
    _stateSub = _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        _onAyahFinished();
      }
    });
    _playCurrentAyah();
  }

  Future<void> _playCurrentAyah() async {
    _waitTimer?.cancel();
    final ayah = widget.ayahs[_currentIndex];
    final audioUrl = ayah.audioUrl;
    if (audioUrl == null) return;

    await AppSettingsService.saveLastRead(widget.surah.number, ayah.numberInSurah);

    if (mounted) {
      setState(() {
        _hasError = false;
        _status = 'الشيخ يقرأ الآن...';
      });
    }

    try {
      await _player.setAudioSource(
        AudioSource.uri(
          Uri.parse(audioUrl),
          tag: MediaItem(
            id: 'talqeen_${widget.surah.number}_${ayah.numberInSurah}',
            album: 'رتّل • التلقين',
            title: 'سورة ${widget.surah.name} - آية ${ayah.numberInSurah}',
            artist: widget.reciter.name,
          ),
        ),
      );
      await _player.setSpeed(0.75);
      await _player.play();
    } catch (_) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _status = 'تعذر تحميل الصوت، تأكد من اتصال الإنترنت';
        });
      }
    }
  }

  void _onAyahFinished() {
    if (!mounted) return;
    final ayahDur = _player.duration ?? const Duration(seconds: 4);
    int remaining = ayahDur.inSeconds.clamp(3, 20);
    setState(() => _status = 'دورك الآن: ردد الآية ($remaining ث)...');

    _waitTimer?.cancel();
    _waitTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      remaining--;
      if (remaining <= 0) {
        timer.cancel();
        if (_currentIndex + 1 < widget.ayahs.length) {
          setState(() => _currentIndex++);
          _playCurrentAyah();
        } else {
          setState(() => _status = 'ما شاء الله، أتممت السورة!');
        }
      } else {
        setState(() => _status = 'دورك الآن: ردد الآية ($remaining ث)...');
      }
    });
  }

  @override
  void dispose() {
    _waitTimer?.cancel();
    _stateSub?.cancel();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ayah = widget.ayahs[_currentIndex];
    return Scaffold(
      backgroundColor: const Color(0xFF0B141A),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                children: [
                  const Text(
                    'مكالمة التلقين القرآني',
                    style: TextStyle(color: Colors.white70, fontSize: 18),
                  ),
                  const SizedBox(height: 12),
                  SurahAvatar(surah: widget.surah, radius: 44),
                  const SizedBox(height: 12),
                  Text(
                    'سورة ${widget.surah.name}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${widget.reciter.name} • آية ${ayah.numberInSurah}',
                    style: const TextStyle(color: Color(0xFF25D366), fontSize: 18),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    ValueListenableBuilder<double>(
                      valueListenable: AppSettingsService.fontSizeNotifier,
                      builder: (_, fontSize, __) => Text(
                        _hideText
                            ? '•••••• (النص مخفي للتسميع) ••••••'
                            : ayah.text,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'AmiriQuran',
                          color: Colors.white,
                          fontSize: fontSize + 2,
                          height: 1.9,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _status,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _hasError ? Colors.redAccent : Colors.amberAccent,
                        fontSize: 17,
                      ),
                    ),
                    if (_hasError)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: ElevatedButton.icon(
                          onPressed: _playCurrentAyah,
                          icon: const Icon(Icons.refresh),
                          label: const Text('إعادة المحاولة', style: TextStyle(fontSize: 18)),
                        ),
                      ),
                  ],
                ),
              ),
              Column(
                children: [
                  TextButton.icon(
                    onPressed: () => setState(() => _hideText = !_hideText),
                    icon: Icon(
                      _hideText ? Icons.visibility : Icons.visibility_off,
                      color: Colors.white70,
                    ),
                    label: Text(
                      _hideText ? 'إظهار الآية' : 'إخفاء الآية للتسميع',
                      style: const TextStyle(color: Colors.white70, fontSize: 18),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      FloatingActionButton.large(
                        heroTag: 'repeat',
                        backgroundColor: Colors.blueGrey,
                        onPressed: _playCurrentAyah,
                        child: const Icon(Icons.replay, color: Colors.white, size: 36),
                      ),
                      FloatingActionButton.large(
                        heroTag: 'end',
                        backgroundColor: Colors.red,
                        onPressed: () => Navigator.pop(context),
                        child: const Icon(Icons.call_end, color: Colors.white, size: 36),
                      ),
                      FloatingActionButton.large(
                        heroTag: 'next',
                        backgroundColor: const Color(0xFF25D366),
                        onPressed: _currentIndex + 1 < widget.ayahs.length
                            ? () {
                                setState(() => _currentIndex++);
                                _playCurrentAyah();
                              }
                            : null,
                        child: const Icon(Icons.arrow_forward, color: Colors.white, size: 36),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
