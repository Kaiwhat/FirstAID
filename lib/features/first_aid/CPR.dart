import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:audioplayers/audioplayers.dart';

/// =====================================================
/// 入口（示範）：導覽到各個教學
/// =====================================================
class FirstAidHome extends StatelessWidget {
  const FirstAidHome({super.key});

  @override
  Widget build(BuildContext context) {
    final btnStyle = ElevatedButton.styleFrom(
      minimumSize: const Size.fromHeight(56),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('急救教學選單'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ElevatedButton(
            style: btnStyle,
            onPressed: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const CPRSelectionScreen()));
            },
            child: const Text('CPR 教學（大人 / 嬰兒）'),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            style: btnStyle,
            onPressed: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const HeimlichSelectionScreen()));
            },
            child: const Text('哈姆立克 教學（成人 / 嬰兒）'),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            style: btnStyle,
            onPressed: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const AedScreen()));
            },
            child: const Text('AED 教學'),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            style: btnStyle,
            onPressed: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const BleedingScreen()));
            },
            child: const Text('止血 教學'),
          ),
        ],
      ),
    );
  }
}

/// =====================================================
/// 通用資料模型
/// =====================================================
class _StepData {
  final String imageAsset; // 上方圖片（gif / png）
  final String text; // 下方步驟文字（支援多行）
  final String voiceAsset; // 對應語音（assets/xxx.mp3）
  const _StepData(
      {required this.imageAsset, required this.text, required this.voiceAsset});
}

/// =====================================================
/// 通用播放畫面：上圖 / 下清單（逐步語音、每步重複兩次）
/// 可選：是否顯示節拍器（CPR 用）
/// =====================================================
class StepPlayerScreen extends StatefulWidget {
  final String title;
  final List<_StepData> steps;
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

/// =====================================================
/// CPR：選擇頁（大人 / 嬰兒）
/// =====================================================
class CPRSelectionScreen extends StatelessWidget {
  const CPRSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Widget buildBtn({
      required Color color,
      required String label,
      required String asset,
      required VoidCallback onTap,
      Alignment alignment = Alignment.center,
    }) {
      return Align(
        alignment: alignment,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              padding: EdgeInsets.zero,
              minimumSize: const Size(150, 150),
            ),
            onPressed: onTap,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(asset, width: 100, height: 100),
                const SizedBox(height: 10),
                Text(label,
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("選擇 CPR 教學對象"), centerTitle: true),
      body: Column(
        children: [
          Expanded(
            child: buildBtn(
              color: const Color(0xFF68A0FF),
              label: '大人',
              asset: 'assets/adult_icon.png',
              alignment: Alignment.topCenter,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => StepPlayerScreen(
                      title: 'CPR 教學（大人）',
                      steps: cprAdultSteps,
                      showMetronome: true,
                    ),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: buildBtn(
              color: const Color(0xFFAB76F9),
              label: '嬰兒',
              asset: 'assets/child_icon.png',
              alignment: Alignment.bottomCenter,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => StepPlayerScreen(
                      title: 'CPR 教學（嬰兒）',
                      steps: cprInfantSteps,
                      showMetronome: true,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// =====================================================
/// 哈姆立克：選擇頁（成人 / 嬰兒）
/// =====================================================
class HeimlichSelectionScreen extends StatelessWidget {
  const HeimlichSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Widget buildBtn({
      required Color color,
      required String label,
      required String asset,
      required bool isAdult,
      required Alignment alignment,
    }) {
      return Align(
        alignment: alignment,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              padding: EdgeInsets.zero,
              minimumSize: const Size(150, 150),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => StepPlayerScreen(
                    title: isAdult ? '哈姆立克 教學（成人）' : '哈姆立克 教學（嬰兒）',
                    steps: isAdult ? heimlichAdultSteps : heimlichInfantSteps,
                    showMetronome: false,
                  ),
                ),
              );
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(asset, width: 100, height: 100),
                const SizedBox(height: 10),
                Text(label,
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("選擇 哈姆立克 教學對象"), centerTitle: true),
      body: Column(
        children: [
          Expanded(
            child: buildBtn(
              color: const Color(0xFF68A0FF),
              label: '成人',
              asset: 'assets/adult_icon.png',
              isAdult: true,
              alignment: Alignment.topCenter,
            ),
          ),
          Expanded(
            child: buildBtn(
              color: const Color(0xFFAB76F9),
              label: '嬰兒',
              asset: 'assets/child_icon.png',
              isAdult: false,
              alignment: Alignment.bottomCenter,
            ),
          ),
        ],
      ),
    );
  }
}

/// =====================================================
/// AED 畫面（沿用通用播放器）
/// =====================================================
class AedScreen extends StatelessWidget {
  const AedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StepPlayerScreen(
      title: 'AED 教學',
      steps: aedSteps,
      showMetronome: false,
    );
  }
}

/// =====================================================
/// 止血 畫面（沿用通用播放器）
/// =====================================================
class BleedingScreen extends StatelessWidget {
  const BleedingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StepPlayerScreen(
      title: '止血 教學',
      steps: bleedingSteps,
      showMetronome: false,
    );
  }
}

/// =====================================================
/// ★★★ 資料區：將你提供的「急救語音文字檔」帶入 text ★★★
/// =====================================================

/// -----------------------
/// CPR（成人）
/// -----------------------
final List<_StepData> cprAdultSteps = [
  _StepData(
    imageAsset: 'assets/CPR(成人)/CPR(成人)-1.gif',
    text: '第1步驟：評估現場與拍肩檢查反應\n確定周遭安全，輕拍雙肩並大聲詢問「你還好嗎？」—若無反應，立即進行下一步。',
    voiceAsset: 'assets/急救指導語音檔/CPR成人/CPR成人-1.mp3',
  ),
  _StepData(
    imageAsset: 'assets/CPR(成人)/CPR(成人)-2.gif',
    text: '第2步驟：呼叫救援並取 AED\n立刻撥打 119，同時指定旁人去拿 AED；保持通話供救護人員掌握狀況。',
    voiceAsset: 'assets/急救指導語音檔/CPR成人/CPR成人-2.mp3',
  ),
  _StepData(
    imageAsset: 'assets/CPR(成人)/CPR(成人)-3.gif',
    text: '第3步驟：檢查呼吸\n抬下巴、壓額頭，觀察胸口起伏並感受氣流，不超過 10 秒；無正常呼吸或僅喘鳴即開始 CPR。',
    voiceAsset: 'assets/急救指導語音檔/CPR成人/CPR成人-3.mp3',
  ),
  _StepData(
    imageAsset: 'assets/CPR(成人)/CPR(成人)-4.gif',
    text: '第4步驟：正確手位定位\n雙手交疊置於兩乳頭連線中央，手臂打直、肩膀垂直對準胸骨。',
    voiceAsset: 'assets/急救指導語音檔/CPR成人/CPR成人-4.mp3',
  ),
  _StepData(
    imageAsset: 'assets/CPR(成人)/CPR(成人)-5.gif',
    text: '第5步驟：胸外按壓\n以 100–120 次／分鐘節奏垂直下壓 5–6 公分，每次完全回彈，共 30 下。',
    voiceAsset: 'assets/急救指導語音檔/CPR成人/CPR成人-5.mp3',
  ),
  _StepData(
    imageAsset: 'assets/CPR(成人)/CPR(成人)-6.gif',
    text: '第6步驟：開啟氣道\n完成 30 下後，再次仰頭抬顎，捏鼻，準備人工呼吸。',
    voiceAsset: 'assets/急救指導語音檔/CPR成人/CPR成人-6.mp3',
  ),
  _StepData(
    imageAsset: 'assets/CPR(成人)/CPR(成人)-7.gif',
    text: '第7步驟：進行人工呼吸\n口對口吹 2 口氣，每口約 1 秒，見胸部輕微上升即可，避免過度充氣。',
    voiceAsset: 'assets/急救指導語音檔/CPR成人/CPR成人-7.mp3',
  ),
  _StepData(
    imageAsset: 'assets/CPR(成人)/CPR(成人)-8.gif',
    text: '第8步驟：30：2 循環持續施救\n持續「30次按壓加吹2口氣」循環；若 AED 到場，依語音指示操作，直到患者恢復或專業人員接手。',
    voiceAsset: 'assets/急救指導語音檔/CPR成人/CPR成人-8.mp3',
  ),
];

/// -----------------------
/// CPR（嬰兒）
/// -----------------------
final List<_StepData> cprInfantSteps = [
  _StepData(
    imageAsset: 'assets/CPR(嬰兒)/CPR(嬰兒)-1.gif',
    text: '第1步驟：評估現場並檢查反應\n確保環境安全，輕拍足底或肩膀並呼喚；若無反應，立即進行下一步。',
    voiceAsset: 'assets/急救指導語音檔/CPR嬰兒/CPR嬰兒-1.mp3',
  ),
  _StepData(
    imageAsset: 'assets/CPR(嬰兒)/CPR(嬰兒)-2.gif',
    text: '第2步驟：呼叫救援\n撥打 119，或指派旁人求救並取來 AED。',
    voiceAsset: 'assets/急救指導語音檔/CPR嬰兒/CPR嬰兒-2.mp3',
  ),
  _StepData(
    imageAsset: 'assets/CPR(嬰兒)/CPR(嬰兒)-3.gif',
    text: '第3步驟：檢查呼吸\n仰頭微抬下巴，觀察胸腹起伏最多10 秒；若無正常呼吸或僅喘鳴，即刻施救。',
    voiceAsset: 'assets/急救指導語音檔/CPR嬰兒/CPR嬰兒-3.mp3',
  ),
  _StepData(
    imageAsset: 'assets/CPR(嬰兒)/CPR(嬰兒)-4.gif',
    text:
        '第4步驟：手指定位與胸外按壓\n以食指加中指置於兩乳頭連線下方胸骨中央。垂直下壓約嬰兒胸厚 1/3，勿超過 6 公分，節奏 100–120 次／分，共30次。',
    voiceAsset: 'assets/急救指導語音檔/CPR嬰兒/CPR嬰兒-4.mp3',
  ),
  _StepData(
    imageAsset: 'assets/CPR(嬰兒)/CPR(嬰兒)-5.gif',
    text: '第5步驟：開啟氣道\n再次微仰頭抬顎，準備人工呼吸。',
    voiceAsset: 'assets/急救指導語音檔/CPR嬰兒/CPR嬰兒-5.mp3',
  ),
  _StepData(
    imageAsset: 'assets/CPR(嬰兒)/CPR(嬰兒)-6.gif',
    text: '第6步驟：進行人工呼吸\n口對口吹 2 口氣，每口約 1 秒，見胸部輕微上升即可，避免過度充氣。',
    voiceAsset: 'assets/急救指導語音檔/CPR嬰兒/CPR嬰兒-6.mp3',
  ),
  _StepData(
    imageAsset: 'assets/CPR(嬰兒)/CPR(嬰兒)-7.gif',
    text: '第7步驟：30：2 循環持續施救\n持續「30次按壓加吹2口氣」循環；若 AED 到場，依語音指示操作，直到患者恢復或專業人員接手。',
    voiceAsset: 'assets/急救指導語音檔/CPR嬰兒/CPR嬰兒-7.mp3',
  ),
];

/// -----------------------
/// 哈姆立克（成人）
/// -----------------------
final List<_StepData> heimlichAdultSteps = [
  _StepData(
    imageAsset: 'assets/哈姆立克(成人)/哈姆立克(成人)-1.gif',
    text: '第一步驟：觀察重度哽塞徵兆\n看看他是否呼吸困難、完全無聲、臉色發紫。只要符合，就代表是嚴重哽塞，必須立刻處理。',
    voiceAsset: 'assets/急救指導語音檔/哈姆立克成人/哈姆立克成人-1.mp3',
  ),
  _StepData(
    imageAsset: 'assets/哈姆立克(成人)/哈姆立克(成人)-2.gif',
    text: '第二步驟：立即求援\n馬上撥打一一九，或指定現場旁人去求救，爭取救護車到場時間。',
    voiceAsset: 'assets/急救指導語音檔/哈姆立克成人/哈姆立克成人-2.mp3',
  ),
  _StepData(
    imageAsset: 'assets/哈姆立克(成人)/哈姆立克(成人)-3.gif',
    text: '第三步驟：站穩弓箭步\n走到患者背後，前腳穿過雙腿，後腳撐穩，身體貼住他的背部，讓兩人都站得穩。',
    voiceAsset: 'assets/急救指導語音檔/哈姆立克成人/哈姆立克成人-3.mp3',
  ),
  _StepData(
    imageAsset: 'assets/哈姆立克(成人)/哈姆立克(成人)-4.gif',
    text: '第四步驟：拳頭與手臂定位\n握拳，拇指朝內，拳眼放在肚臍上方正中線；另一手包住拳頭，確保施力點正確。',
    voiceAsset: 'assets/急救指導語音檔/哈姆立克成人/哈姆立克成人-4.mp3',
  ),
  _StepData(
    imageAsset: 'assets/哈姆立克(成人)/哈姆立克(成人)-5.gif',
    text: '第五步驟：向後上擠壓，反覆施作\n用力、快速，朝後上方擠壓腹部；一下接一下，直到異物噴出或他失去意識。',
    voiceAsset: 'assets/急救指導語音檔/哈姆立克成人/哈姆立克成人-5.mp3',
  ),
  _StepData(
    imageAsset: 'assets/哈姆立克(成人)/哈姆立克(成人)-6.gif',
    text:
        '第六步驟：若異物未排除，小心仰躺等待救護人員\n若異物仍卡住，他會漸漸癱軟。托住腋下，向後撤步，把他慢慢放成仰躺，保持氣道暢通，等救護人員接手。',
    voiceAsset: 'assets/急救指導語音檔/哈姆立克成人/哈姆立克成人-6.mp3',
  ),
];

/// -----------------------
/// 哈姆立克（嬰兒）
/// -----------------------
final List<_StepData> heimlichInfantSteps = [
  _StepData(
    imageAsset: 'assets/哈姆立克(嬰兒)/哈姆立克(嬰兒)-1.gif',
    text: '第一步驟：辨識哽塞並立即呼救\n觀察嬰兒是否無聲哭泣、臉唇發紫，或努力吸氣卻沒有聲音。只要出現這些嚴重哽塞徵兆，就立刻撥打一一九。',
    voiceAsset: 'assets/急救指導語音檔/哈姆立克嬰兒/哈姆立克嬰兒-1.mp3',
  ),
  _StepData(
    imageAsset: 'assets/哈姆立克(嬰兒)/哈姆立克(嬰兒)-2.gif',
    text: '第二步驟：面朝下托住嬰兒，頭低於身體\n讓嬰兒橫躺在前臂上，臉朝下、頭低於身體，用另一手托住下顎和胸口，保持呼吸道暢通。',
    voiceAsset: 'assets/急救指導語音檔/哈姆立克嬰兒/哈姆立克嬰兒-2.mp3',
  ),
  _StepData(
    imageAsset: 'assets/哈姆立克(嬰兒)/哈姆立克(嬰兒)-3.gif',
    text: '第三步驟：背部拍擊 5 次\n手掌根對準兩肩胛骨之間，快速向內拍擊五下；每一下後都留意異物是否吐出。',
    voiceAsset: 'assets/急救指導語音檔/哈姆立克嬰兒/哈姆立克嬰兒-3.mp3',
  ),
  _StepData(
    imageAsset: 'assets/哈姆立克(嬰兒)/哈姆立克(嬰兒)-4.gif',
    text: '第四步驟：翻面壓胸 5 次\n穩定翻轉嬰兒，面朝上仍保持頭低。以兩指按在兩乳頭連線中點下方一指寬處，垂直下壓約 2.5 公分，共五次。',
    voiceAsset: 'assets/急救指導語音檔/哈姆立克嬰兒/哈姆立克嬰兒-4.mp3',
  ),
  _StepData(
    imageAsset: 'assets/哈姆立克(嬰兒)/哈姆立克(嬰兒)-5.gif',
    text: '第五步驟：檢查異物是否排出\n輕輕撥開嘴唇，僅用目視確認；如看見異物，側身倒出，不要盲目挖取。',
    voiceAsset: 'assets/急救指導語音檔/哈姆立克嬰兒/哈姆立克嬰兒-5.mp3',
  ),
  _StepData(
    imageAsset: 'assets/哈姆立克(嬰兒)/哈姆立克(嬰兒)-6.gif',
    text: '第六步驟：重複拍背與壓胸\n若異物仍未排出，在拍背五下與壓胸五下之間反覆交替，直到異物清除或救護人員接手。',
    voiceAsset: 'assets/急救指導語音檔/哈姆立克嬰兒/哈姆立克嬰兒-6.mp3',
  ),
];

/// -----------------------
/// AED
/// -----------------------
final List<_StepData> aedSteps = [
  _StepData(
    imageAsset: 'assets/AED/AED-1.gif',
    text: '第1步驟：立即打開 AED\n看到 AED，立刻取出並打開保護箱，準備救命。',
    voiceAsset: 'assets/急救指導語音檔/AED/AED-1.mp3',
  ),
  _StepData(
    imageAsset: 'assets/AED/AED-2.gif',
    text: '第2步驟：開機並聽語音\n按下電源鍵，所有後續動作都跟著機器語音指示。',
    voiceAsset: 'assets/急救指導語音檔/AED/AED-2.mp3',
  ),
  _StepData(
    imageAsset: 'assets/AED/AED-3.gif',
    text: '第3步驟：裸露胸壁\n撕開或剪開上衣，確保胸口完全裸露且保持乾燥。',
    voiceAsset: 'assets/急救指導語音檔/AED/AED-3.mp3',
  ),
  _StepData(
    imageAsset: 'assets/AED/AED-4.gif',
    text:
        '第4步驟：貼妥兩片電擊貼片\n第一片貼在左側乳頭上方，具腋下10-15公分處，第二片貼在右側肋骨下方處，兩片成斜對角，貼片中心緊貼皮膚。',
    voiceAsset: 'assets/急救指導語音檔/AED/AED-4.mp3',
  ),
  _StepData(
    imageAsset: 'assets/AED/AED-5.gif',
    text: '第5步驟：連接貼片導線\n把導線插頭插進 AED；如機型貼片已預連接，可略過此步。',
    voiceAsset: 'assets/急救指導語音檔/AED/AED-5.mp3',
  ),
  _StepData(
    imageAsset: 'assets/AED/AED-6.gif',
    text: '第6步驟：分析心律，勿碰患者\n語音提示「分析心律中」時，所有人雙手離開，確認沒人接觸患者。',
    voiceAsset: 'assets/急救指導語音檔/AED/AED-6.mp3',
  ),
  _StepData(
    imageAsset: 'assets/AED/AED-7.gif',
    text: '第7步驟：電擊前清場\nAED 說「建議電擊」時，大聲喊：「大家離開！」再次確認四周無人碰觸。',
    voiceAsset: 'assets/急救指導語音檔/AED/AED-7.mp3',
  ),
  _StepData(
    imageAsset: 'assets/AED/AED-8.gif',
    text: '第8步驟：按下電擊鈕\n按下閃爍的紅色電擊鍵，完成電擊。',
    voiceAsset: 'assets/急救指導語音檔/AED/AED-8.mp3',
  ),
  _StepData(
    imageAsset: 'assets/AED/AED-9.gif',
    text:
        '第9步驟：立即胸外按壓 2 分鐘\n電擊後立刻開始 CPR：雙手重疊壓在胸骨中央，每分鐘 100–120 下，深度 5–6 公分，持續約 2 分鐘。',
    voiceAsset: 'assets/急救指導語音檔/AED/AED-9.mp3',
  ),
  _StepData(
    imageAsset: 'assets/AED/AED-10.gif',
    text: '第10步驟：AED 每 2 分鐘自動分析心律\n聽到「分析心律」再度暫停按壓；只有在分析心律時才停止 CPR。',
    voiceAsset: 'assets/急救指導語音檔/AED/AED-10.mp3',
  ),
  _StepData(
    imageAsset: 'assets/AED/AED-11.gif',
    text: '第11步驟：持續循環\n重複「分析心律及CPR」循環，直到患者恢復呼吸或救護人員接手。',
    voiceAsset: 'assets/急救指導語音檔/AED/AED-11.mp3',
  ),
];

/// -----------------------
/// 止血
/// -----------------------
final List<_StepData> bleedingSteps = [
  _StepData(
    imageAsset: 'assets/止血/止血-1.gif',
    text: '第1步驟：確認安全並直接加壓\n環顧四周，確定自己與傷患都不受威脅，立刻用手或乾淨布料壓在出血點上。',
    voiceAsset: 'assets/急救指導語音檔/止血/止血-1.mp3',
  ),
  _StepData(
    imageAsset: 'assets/止血/止血-2.gif',
    text: '第2步驟：立即撥打 119 \n保持壓力不放，自己或指定旁人立刻撥 119。',
    voiceAsset: 'assets/急救指導語音檔/止血/止血-2.mp3',
  ),
  _StepData(
    imageAsset: 'assets/止血/止血-3.gif',
    text: '第3步驟：覆蓋乾淨布料持續加壓\n拿乾淨紗布或衣物覆蓋在傷口上，再次用力壓住，避免血沾手也增強止血效果。',
    voiceAsset: 'assets/急救指導語音檔/止血/止血-3.mp3',
  ),
  _StepData(
    imageAsset: 'assets/止血/止血-4.gif',
    text: '第4步驟：保持加壓至少五分鐘\n不要反覆掀開查看！持續穩定加壓至少5 分鐘。',
    voiceAsset: 'assets/急救指導語音檔/止血/止血-4.mp3',
  ),
  _StepData(
    imageAsset: 'assets/止血/止血-5.gif',
    text: '第5步驟：必要時使用止血帶（四肢專用）\n若出血位於手臂或腿且直接加壓無效，將止血帶綁在傷口上方 5-7 公分並記下時間。',
    voiceAsset: 'assets/急救指導語音檔/止血/止血-5.mp3',
  ),
  _StepData(
    imageAsset: 'assets/止血/止血-6.gif',
    text: '第6步驟：平躺保暖\n讓傷患仰躺，將受傷肢體略抬高，蓋乾淨衣物或毯子防失溫。',
    voiceAsset: 'assets/急救指導語音檔/止血/止血-6.mp3',
  ),
  _StepData(
    imageAsset: 'assets/止血/止血-7.gif',
    text: '第7步驟：持續觀察並等待救援\n在等待救護車期間，隨時注意意識與呼吸；若出現昏迷或惡化，立刻回報 119 更新狀況。',
    voiceAsset: 'assets/急救指導語音檔/止血/止血-7.mp3',
  ),
];
