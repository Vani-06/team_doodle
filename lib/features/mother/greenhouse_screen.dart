import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'dart:io';

import '../../core/theme/app_theme.dart';
import '../../providers/journal_provider.dart';
import '../../services/sentiment_service.dart';

class GreenhouseScreen extends ConsumerStatefulWidget {
  const GreenhouseScreen({super.key});

  @override
  ConsumerState<GreenhouseScreen> createState() => _GreenhouseScreenState();
}

class _GreenhouseScreenState extends ConsumerState<GreenhouseScreen> {
  final _textCtrl = TextEditingController();
  final _audioRecorder = AudioRecorder();
  final _audioPlayer = AudioPlayer();

  bool _isRecording = false;
  bool _isSaving = false;
  bool _showSuccess = false;
  String? _audioPath;
  SentimentResult? _lastResult;
  Duration _recordDuration = Duration.zero;

  @override
  void dispose() {
    _textCtrl.dispose();
    _audioRecorder.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _toggleRecording() async {
    HapticFeedback.mediumImpact();

    if (_isRecording) {
      final path = await _audioRecorder.stop();
      setState(() {
        _isRecording = false;
        _audioPath = path;
      });
    } else {
      final hasPermission = await _audioRecorder.hasPermission();
      if (!hasPermission) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Microphone permission needed 🎙️'),
              backgroundColor: AppColors.warmPeach,
            ),
          );
        }
        return;
      }

      final dir = await getApplicationDocumentsDirectory();
      final filename =
          'journal_${DateTime.now().millisecondsSinceEpoch}.m4a';
      final path = p.join(dir.path, 'audio', filename);
      await Directory(p.dirname(path)).create(recursive: true);

      await _audioRecorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc),
        path: path,
      );
      setState(() {
        _isRecording = true;
        _audioPath = null;
        _recordDuration = Duration.zero;
      });

      // Tick recording duration
      _tickDuration();
    }
  }

  void _tickDuration() async {
    while (_isRecording && mounted) {
      await Future.delayed(const Duration(seconds: 1));
      if (mounted && _isRecording) {
        setState(() => _recordDuration += const Duration(seconds: 1));
      }
    }
  }

  Future<void> _playAudio() async {
    if (_audioPath != null) {
      await _audioPlayer.play(DeviceFileSource(_audioPath!));
    }
  }

  Future<void> _saveEntry() async {
    if (_textCtrl.text.trim().isEmpty && _audioPath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add some thoughts or a recording first 🌸'),
          backgroundColor: AppColors.warmPeach,
        ),
      );
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() => _isSaving = true);

    final result = await ref.read(journalNotifierProvider.notifier).saveEntry(
          text: _textCtrl.text.trim(),
          audioPath: _audioPath,
        );

    setState(() {
      _isSaving = false;
      _lastResult = result;
      _showSuccess = true;
    });

    HapticFeedback.heavyImpact();
    await Future.delayed(const Duration(seconds: 3));
    if (mounted) {
      setState(() => _showSuccess = false);
      _textCtrl.clear();
      _audioPath = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFF5F0), Color(0xFFE8F5E8), Color(0xFFF5F0FF)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  // ── Header ────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => context.pop(),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.8),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                  color: AppColors.sageGreenLight),
                            ),
                            child: const Icon(Icons.arrow_back_rounded,
                                size: 20, color: AppColors.textPrimary),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '🌿 The Greenhouse',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            Text(
                              'Your private sanctuary',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Privacy badge
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.sageGreenPale,
                        borderRadius: BorderRadius.circular(20),
                        border:
                            Border.all(color: AppColors.sageGreenLight),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.lock_outline_rounded,
                              size: 14, color: AppColors.sageGreen),
                          const SizedBox(width: 6),
                          Text(
                            'Stays on your device — always private',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: AppColors.sageGreen,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ).animate().fadeIn(delay: 100.ms),

                  const SizedBox(height: 16),

                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── Text Journal ─────────────────────────
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.75),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                  color: AppColors.sageGreenLight,
                                  width: 1.5),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.04),
                                  blurRadius: 16,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: TextField(
                              controller: _textCtrl,
                              maxLines: 8,
                              minLines: 5,
                              style:
                                  Theme.of(context).textTheme.bodyLarge?.copyWith(
                                        height: 1.7,
                                        color: AppColors.textPrimary,
                                      ),
                              decoration: InputDecoration(
                                hintText:
                                    "What's on your heart today?\nNo judgement here, just your garden... 🌱",
                                hintStyle: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                        color: AppColors.textHint,
                                        height: 1.7),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.all(20),
                              ),
                            ),
                          ).animate().fadeIn(delay: 200.ms),

                          const SizedBox(height: 20),

                          // ── Audio Recording ──────────────────────
                          Text(
                            'Or record a voice note 🎙️',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ).animate().fadeIn(delay: 300.ms),
                          const SizedBox(height: 12),

                          _AudioWidget(
                            isRecording: _isRecording,
                            audioPath: _audioPath,
                            duration: _recordDuration,
                            onToggle: _toggleRecording,
                            onPlay: _playAudio,
                          ).animate().fadeIn(delay: 350.ms),

                          const SizedBox(height: 28),

                          // ── Save Button ──────────────────────────
                          GestureDetector(
                            onTap: _isSaving ? null : _saveEntry,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              width: double.infinity,
                              height: 56,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    AppColors.sageGreen,
                                    AppColors.sageGreenLight,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        AppColors.sageGreen.withOpacity(0.35),
                                    blurRadius: 20,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: _isSaving
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Text(
                                        '🌸  Save to Garden',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                          fontFamily: 'Nunito',
                                        ),
                                      ),
                              ),
                            ),
                          ).animate().fadeIn(delay: 400.ms),

                          const SizedBox(height: 24),

                          // ── Past Entries ─────────────────────────
                          Text(
                            'Recent entries',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ).animate().fadeIn(delay: 450.ms),
                          const SizedBox(height: 12),
                          _JournalHistory(),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // ── Success Overlay ────────────────────────────────────
              if (_showSuccess && _lastResult != null)
                _SuccessOverlay(result: _lastResult!),
            ],
          ),
        ),
      ),
    );
  }
}

class _AudioWidget extends StatelessWidget {
  final bool isRecording;
  final String? audioPath;
  final Duration duration;
  final VoidCallback onToggle;
  final VoidCallback onPlay;

  const _AudioWidget({
    required this.isRecording,
    required this.audioPath,
    required this.duration,
    required this.onToggle,
    required this.onPlay,
  });

  String _fmtDuration(Duration d) =>
      '${d.inMinutes.toString().padLeft(2, '0')}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isRecording
            ? AppColors.roseQuartzPale
            : Colors.white.withOpacity(0.7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isRecording ? AppColors.roseQuartz : AppColors.sageGreenLight,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          // Record/Stop button
          GestureDetector(
            onTap: onToggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isRecording ? AppColors.error : AppColors.roseQuartz,
                boxShadow: [
                  BoxShadow(
                    color: (isRecording ? AppColors.error : AppColors.roseQuartz)
                        .withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
          )
              .animate(target: isRecording ? 1 : 0)
              .scaleXY(begin: 1, end: 1.1, duration: 600.ms)
              .then()
              .scaleXY(end: 1, duration: 600.ms),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isRecording
                      ? 'Recording... ${_fmtDuration(duration)}'
                      : audioPath != null
                          ? 'Recording saved ✅'
                          : 'Tap to record',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isRecording
                            ? AppColors.error
                            : AppColors.textPrimary,
                      ),
                ),
                if (isRecording)
                  Text(
                    'Tap the stop button when done',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                if (audioPath != null && !isRecording)
                  Text(
                    'Saved locally on your device',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.sageGreen,
                        ),
                  ),
              ],
            ),
          ),

          if (audioPath != null && !isRecording)
            GestureDetector(
              onTap: onPlay,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.sageGreenPale,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.sageGreenLight),
                ),
                child: const Icon(Icons.play_arrow_rounded,
                    color: AppColors.sageGreen, size: 22),
              ),
            ),
        ],
      ),
    );
  }
}

class _JournalHistory extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(journalNotifierProvider);

    return entries.when(
      loading: () => const SizedBox(
        height: 60,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => const SizedBox.shrink(),
      data: (list) {
        if (list.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.5),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Center(
              child: Text(
                'Your first entry will bloom here 🌸',
                style: TextStyle(
                  fontFamily: 'Nunito',
                  color: AppColors.textHint,
                  fontSize: 14,
                ),
              ),
            ),
          );
        }
        return Column(
          children: list.take(5).map((e) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.7),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.sageGreenLight),
              ),
              child: Row(
                children: [
                  Text(
                    e.weather == 'sunny'
                        ? '☀️'
                        : e.weather == 'cloudy'
                            ? '⛅'
                            : '🌧️',
                    style: const TextStyle(fontSize: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.text.isEmpty
                              ? '🎙️ Voice note'
                              : (e.text.length > 60
                                  ? '${e.text.substring(0, 60)}...'
                                  : e.text),
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppColors.textPrimary,
                                  ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _formatDate(e.timestamp),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    SentimentService.moodLabel(e.moodScore),
                    style: const TextStyle(fontSize: 11, fontFamily: 'Nunito'),
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }

  String _formatDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${dt.day} ${months[dt.month - 1]}, ${_pad(dt.hour)}:${_pad(dt.minute)}';
  }

  String _pad(int n) => n.toString().padLeft(2, '0');
}

class _SuccessOverlay extends StatelessWidget {
  final SentimentResult result;

  const _SuccessOverlay({required this.result});

  @override
  Widget build(BuildContext context) {
    final weatherEmoji = result.weather == 'sunny'
        ? '☀️'
        : result.weather == 'cloudy'
            ? '⛅'
            : '🌧️';

    final label = SentimentService.moodLabel(result.score);

    return Container(
      color: Colors.black.withOpacity(0.35),
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 40),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 40,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(weatherEmoji, style: const TextStyle(fontSize: 56))
                  .animate()
                  .scale(
                    begin: const Offset(0, 0),
                    curve: Curves.elasticOut,
                    duration: 700.ms,
                  ),
              const SizedBox(height: 16),
              Text(
                'Your garden heard you',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                textAlign: TextAlign.center,
              ).animate(delay: 200.ms).fadeIn(),
              const SizedBox(height: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ).animate(delay: 300.ms).fadeIn(),
              const SizedBox(height: 8),
              Text(
                'Saved privately. Your garden\'s weather has been updated.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textHint,
                    ),
              ).animate(delay: 400.ms).fadeIn(),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 300.ms);
  }
}
