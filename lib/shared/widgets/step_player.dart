import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:audioplayers/audioplayers.dart';
import '/shared/models/step_data.dart';

/// =====================================================
/// 通用播放畫面：上圖 / 下清單（逐步語音、每步重複兩次）
/// 可選：是否顯示節拍器（CPR 用）
/// =====================================================
class StepPlayerScreen extends StatefulWidget {
  final String title;
  final List<StepData> steps;
  final bool showMetronome;

  const StepPlayerScreen({
    super.key,
    required this.title,
    required this.steps,
    this.showMetronome = false,
  });

  @override
  State<StepPlayerScreen> createState() => _StepPlayerScreenState();
}

class _StepPlayerScreenState extends State<StepPlayerScreen> {
  int _current = 0;

  late final AudioPlayer _bgPlayer; // 背景節拍器（可選）
  late final AudioPlayer _stepPlayer; // 單步語音播放器
  StreamSubscription<void>? _onStepCompleteSub;

  bool _metronomeOn = false;
  int _repeatCount = 0; // 0：第一次播完；1：第二次播完（下一步）

  final ScrollController _listController = ScrollController();

  @override
  void initState() {
    super.initState();

    // 讓不同播放器可以同時播，不互相打斷
    final ctx = AudioContext(
      iOS: AudioContextIOS(
        category: AVAudioSessionCategory.playback,
        options: {
          AVAudioSessionOptions.mixWithOthers,
        },
      ),
      android: AudioContextAndroid(
        isSpeakerphoneOn: false,
        stayAwake: false,
        // 類型可依實測調整，metronome 可視為 sonification / speech 皆可
        contentType: AndroidContentType.music,
        usageType: AndroidUsageType.media,
        // 使用可暫時、可壓低他人音量的 audio focus，避免把另一個 player搶停
        audioFocus: AndroidAudioFocus.gainTransientMayDuck,
      ),
    );

    AudioPlayer.global.setAudioContext(ctx);

    _bgPlayer = AudioPlayer()..setReleaseMode(ReleaseMode.loop);
    _stepPlayer = AudioPlayer()..setReleaseMode(ReleaseMode.stop);

    // 進場即開節拍器（loop 不要停）
    if (widget.showMetronome) {
      _startMetronome();
    } else {
      _metronomeOn = false; // 保險
    }

    // 播第一步語音
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _playStep(0);
      _scrollToIndex(0);
    });

    // 每步語音播完：先重播一次，再進下一步（最後一步結束後回到第一步）
    _onStepCompleteSub = _stepPlayer.onPlayerComplete.listen((_) async {
      if (!mounted) return;
      if (_repeatCount == 0) {
        _repeatCount = 1;
        await _replayCurrentStep();
      } else {
        _repeatCount = 0;
        if (_current < widget.steps.length - 1) {
          await _playStep(_current + 1);
        } else {
          await _playStep(0);
        }
      }
    });
  }

  @override
  void dispose() {
    _onStepCompleteSub?.cancel();
    _stepPlayer.dispose();
    _bgPlayer.dispose();
    _listController.dispose();
    super.dispose();
  }

  Future<void> _startMetronome() async {
    try {
      await _bgPlayer.stop();
      // 請在 pubspec.yaml 宣告 assets/CPR.mp3
      await _bgPlayer.play(AssetSource('CPR.mp3'));
      if (mounted) setState(() => _metronomeOn = true);
    } catch (e) {
      debugPrint('節拍器播放失敗: $e');
    }
  }

  Future<void> _stopMetronome() async {
    try {
      await _bgPlayer.stop();
      if (mounted) setState(() => _metronomeOn = false);
    } catch (e) {
      debugPrint('節拍器停止失敗: $e');
    }
  }

  Future<void> _toggleMetronome() async {
    if (!widget.showMetronome) return;
    if (_metronomeOn) {
      await _stopMetronome();
    } else {
      await _startMetronome();
    }
  }

  Future<void> _playStep(int index) async {
    if (index < 0 || index >= widget.steps.length) return;
    setState(() => _current = index);
    _repeatCount = 0;

    final asset = widget.steps[index].voiceAsset;
    try {
      await _stepPlayer.stop();
      final relative = asset.replaceFirst('assets/', '');
      await _stepPlayer.play(AssetSource(relative));
    } catch (e) {
      debugPrint('步驟語音播放失敗: $asset\n$e');
    }

    _scrollToIndex(index);
  }

  Future<void> _replayCurrentStep() async {
    final asset = widget.steps[_current].voiceAsset;
    try {
      await _stepPlayer.stop();
      final relative = asset.replaceFirst('assets/', '');
      await _stepPlayer.play(AssetSource(relative));
    } catch (e) {
      debugPrint('重播語音失敗: $asset\n$e');
    }
  }

  void _scrollToIndex(int index) {
    if (!_listController.hasClients) return;
    final target =
        (index * 140.0).clamp(0.0, _listController.position.maxScrollExtent);
    _listController.animateTo(
      target,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cur = widget.steps[_current];

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      floatingActionButton: widget.showMetronome
          ? FloatingActionButton.extended(
              onPressed: _toggleMetronome,
              icon: Icon(_metronomeOn ? Icons.music_off : Icons.play_arrow),
              label: Text(_metronomeOn ? '停止節拍器' : '開始節拍器'),
            )
          : null,
      body: Column(
        children: [
          // 上半部：當前步驟圖
          Expanded(
            flex: 1,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Image.asset(
                  cur.imageAsset,
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                ),
              ),
            ),
          ),
          // 下半部：步驟清單
          Expanded(
            flex: 1,
            child: ListView.builder(
              controller: _listController,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              itemCount: widget.steps.length,
              itemBuilder: (context, i) {
                final step = widget.steps[i];
                final isActive = i == _current;
                return InkWell(
                  onTap: () => _playStep(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isActive
                          ? Colors.blue.withOpacity(0.10)
                          : Colors.white,
                      border: Border.all(
                        color: isActive ? Colors.blue : Colors.black26,
                        width: isActive ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor:
                              isActive ? Colors.blue : Colors.grey.shade400,
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            step.text,
                            style: TextStyle(
                              fontSize: 16,
                              height: 1.4,
                              fontWeight:
                                  isActive ? FontWeight.w700 : FontWeight.w500,
                              color: isActive ? Colors.black : Colors.black87,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(isActive ? Icons.volume_up : Icons.play_arrow,
                            color: isActive ? Colors.blue : Colors.grey),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
