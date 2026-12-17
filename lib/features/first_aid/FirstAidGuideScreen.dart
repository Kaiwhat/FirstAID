import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:audioplayers/audioplayers.dart';

/// 首頁：選擇要查看的急救教學
class FirstAidGuideScreen extends StatelessWidget {
  final List<Map<String, String>> guides = [
    {'title': 'CPR 心肺復甦術（成人）', 'image': 'assets/CPR_icon.jpg', 'type': 'CPR成人'},
    {'title': 'CPR 心肺復甦術（嬰兒）', 'image': 'assets/CPR_icon.jpg', 'type': 'CPR嬰兒'},
    {
      'title': '哈姆立克法（成人）',
      'image': 'assets/heimlich_icon.jpg',
      'type': '哈姆立克成人'
    },
    {
      'title': '哈姆立克法（嬰兒）',
      'image': 'assets/heimlich_icon.jpg',
      'type': '哈姆立克嬰兒'
    },
    {'title': '止血', 'image': 'assets/heimlich_icon.jpg', 'type': '止血'},
    {'title': 'AED 使用教學', 'image': 'assets/aed.png', 'type': 'AED使用教學'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('急救指導選擇')),
      body: ListView.builder(
        itemCount: guides.length,
        itemBuilder: (context, index) {
          final guide = guides[index];
          return Card(
            margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              leading: Image.asset(
                guide['image']!,
                width: 50,
                height: 50,
                fit: BoxFit.cover,
              ),
              title: Text(guide['title']!),
              trailing: Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FirstAidDetailScreen(
                      type: guide['type']!,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

/// 詳細頁：根據 type 顯示對應的步驟與 GIF
class FirstAidDetailScreen extends StatefulWidget {
  final String type;
  const FirstAidDetailScreen({required this.type});

  @override
  State<FirstAidDetailScreen> createState() => _FirstAidDetailScreenState();
}

class _FirstAidDetailScreenState extends State<FirstAidDetailScreen> {
  late final AudioPlayer _player;
  StreamSubscription<void>? _completeSub;

  /// ✅ 使用正確的 Carousel 控制器類別
  final CarouselSliderController _carouselController =
      CarouselSliderController();

  late final List<Map<String, String>> _steps;
  int _currentIndex = 0;

  /// 本頁音檔已完整播放的次數（0 → 準備中／正在第一次，1 → 第一次播完，2 → 第二次播完）
  int _playedTimes = 0;
  bool _hintShown = false;

  static const Map<String, List<Map<String, String>>> aidSteps = {
    'CPR成人': [
      {
        'image': 'assets/CPR(成人)/CPR(成人)-1.gif',
        'text': '第1步驟：評估現場與拍肩檢查反應\n確定周遭安全，輕拍雙肩並大聲詢問「你還好嗎？」—若無反應，立即進行下一步。'
      },
      {
        'image': 'assets/CPR(成人)/CPR(成人)-2.gif',
        'text': '第2步驟：呼叫救援並取 AED\n立刻撥打 119，同時指定旁人去拿 AED；保持通話供救護人員掌握狀況。'
      },
      {
        'image': 'assets/CPR(成人)/CPR(成人)-3.gif',
        'text': '第3步驟：檢查呼吸\n抬下巴、壓額頭，觀察胸口起伏並感受氣流，不超過 10 秒；無正常呼吸或僅喘鳴即開始 CPR。'
      },
      {
        'image': 'assets/CPR(成人)/CPR(成人)-4.gif',
        'text': '第4步驟：正確手位定位\n雙手交疊置於兩乳頭連線中央，手臂打直、肩膀垂直對準胸骨。'
      },
      {
        'image': 'assets/CPR(成人)/CPR(成人)-5.gif',
        'text': '第5步驟：胸外按壓\n以 100–120 次／分鐘節奏垂直下壓 5–6 公分，每次完全回彈，共 30 下。'
      },
      {
        'image': 'assets/CPR(成人)/CPR(成人)-6.gif',
        'text': '第6步驟：開啟氣道\n完成 30 下後，再次仰頭抬顎，捏鼻，準備人工呼吸。'
      },
      {
        'image': 'assets/CPR(成人)/CPR(成人)-7.gif',
        'text': '第7步驟：進行人工呼吸\n口對口吹 2 口氣，每口約 1 秒，見胸部輕微上升即可，避免過度充氣。'
      },
      {
        'image': 'assets/CPR(成人)/CPR(成人)-8.gif',
        'text':
            '第8步驟：30：2 循環持續施救\n持續「30次按壓加吹2口氣」循環；若 AED 到場，依語音指示操作，直到患者恢復或專業人員接手。'
      },
    ],
    'CPR嬰兒': [
      {
        'image': 'assets/CPR(嬰兒)/CPR(嬰兒)-1.gif',
        'text': '第1步驟：評估現場並檢查反應\n確保環境安全，輕拍足底或肩膀並呼喚；\n若無反應，立即進行下一步。'
      },
      {
        'image': 'assets/CPR(嬰兒)/CPR(嬰兒)-2.gif',
        'text': '第2步驟：呼叫救援\n撥打 119，或指派旁人求救並取來 AED。'
      },
      {
        'image': 'assets/CPR(嬰兒)/CPR(嬰兒)-3.gif',
        'text': '第3步驟：檢查呼吸\n仰頭微抬下巴，觀察胸腹起伏最多10 秒；\n若無正常呼吸或僅喘鳴，即刻施救。'
      },
      {
        'image': 'assets/CPR(嬰兒)/CPR(嬰兒)-4-1.gif',
        'text':
            '第4步驟：手指定位與胸外按壓\n以食指加中指置於兩乳頭連線下方胸骨中央。垂直下壓約嬰兒胸厚 1/3，\n勿超過 6 公分，節奏 100–120 次／分，\n共30次。'
      },
      {
        'image': 'assets/CPR(嬰兒)/CPR(嬰兒)-5.gif',
        'text': '第5步驟：開啟氣道\n再次微仰頭抬顎，準備人工呼吸。'
      },
      {
        'image': 'assets/CPR(嬰兒)/CPR(嬰兒)-6.gif',
        'text': '第6步驟：進行人工呼吸\n口對口吹 2 口氣，每口約 1 秒，\n見胸部輕微上升即可，避免過度充氣。'
      },
      {
        'image': 'assets/CPR(嬰兒)/CPR(嬰兒)-7.gif',
        'text':
            '第7步驟：30：2 循環持續施救\n持續「30次按壓加吹2口氣」循環；\n若 AED 到場，依語音指示操作，\n直到患者恢復或專業人員接手。'
      }
    ],
    '哈姆立克成人': [
      {
        'image': 'assets/哈姆立克(成人)/哈姆立克(成人)-1.gif',
        'text': '第1步驟：觀察重度哽塞徵兆\n看看他是否呼吸困難、完全無聲、臉色發紫。\n只要符合，就代表是嚴重哽塞，\n必須立刻處理。'
      },
      {
        'image': 'assets/哈姆立克(成人)/哈姆立克(成人)-2.gif',
        'text': '第2步驟：立即求援\n馬上撥打一一九，或指定現場旁人去求救，爭取救護車到場時間。'
      },
      {
        'image': 'assets/哈姆立克(成人)/哈姆立克(成人)-3.gif',
        'text': '第3步驟：站穩弓箭步\n走到患者背後，前腳穿過雙腿，後腳撐穩，身體貼住他的背部，讓兩人都站得穩。'
      },
      {
        'image': 'assets/哈姆立克(成人)/哈姆立克(成人)-4.gif',
        'text': '第4步驟：拳頭與手臂定位\n握拳，拇指朝內，拳眼放在肚臍上方正中線；\n另一手包住拳頭，確保施力點正確。'
      },
      {
        'image': 'assets/哈姆立克(成人)/哈姆立克(成人)-5.gif',
        'text': '第5步驟：向後上擠壓，反覆施作\n用力、快速，朝後上方擠壓腹部；\n一下接一下，直到異物噴出或他失去意識。'
      },
      {
        'image': 'assets/哈姆立克(成人)/哈姆立克(成人)-6.gif',
        'text':
            '第6步驟：若異物未排除，小心仰躺等待救護人員\n若異物仍卡住，他會漸漸癱軟。\n托住腋下，向後撤步，把他慢慢放成仰躺，保持氣道暢通，等救護人員接手。'
      },
    ],
    '哈姆立克嬰兒': [
      {
        'image': 'assets/哈姆立克(嬰兒)/哈姆立克(嬰兒)-1.gif',
        'text':
            '第1步驟：辨識哽塞並立即呼救\n觀察嬰兒是否無聲哭泣、臉唇發紫，或努力吸氣卻沒有聲音。\n只要出現這些嚴重哽塞徵兆，就立刻撥打一一九。'
      },
      {
        'image': 'assets/哈姆立克(嬰兒)/哈姆立克(嬰兒)-2.gif',
        'text':
            '第2步驟：面朝下托住嬰兒，頭低於身體\n讓嬰兒橫躺在前臂上，臉朝下、\n頭低於身體，用另一手托住下顎和胸口，\n保持呼吸道暢通。'
      },
      {
        'image': 'assets/哈姆立克(嬰兒)/哈姆立克(嬰兒)-3.gif',
        'text': '第3步驟：背部拍擊 5 次\n手掌根對準兩肩胛骨之間，快速向內拍擊五下；每一下後都留意異物是否吐出。'
      },
      {
        'image': 'assets/哈姆立克(嬰兒)/哈姆立克(嬰兒)-4.gif',
        'text':
            '第4步驟：翻面壓胸 5 次\n穩定翻轉嬰兒，面朝上仍保持頭低。\n以兩指按在兩乳頭連線中點下方一指寬處，\n垂直下壓約 2.5 公分，共五次。'
      },
      {
        'image': 'assets/哈姆立克(嬰兒)/哈姆立克(嬰兒)-5.gif',
        'text': '第5步驟：檢查異物是否排出\n輕輕撥開嘴唇，僅用目視確認；\n如看見異物，側身倒出，不要盲目挖取。'
      },
      {
        'image': 'assets/哈姆立克(嬰兒)/哈姆立克(嬰兒)-6.gif',
        'text': '第6步驟：重複拍背與壓胸\n若異物仍未排出，在拍背五下與壓胸五下之間反覆交替，直到異物清除或救護人員接手。'
      },
    ],
    '止血': [
      {
        'image': 'assets/止血/止血-1.gif',
        'text': '第1步驟：確認安全並直接加壓\n環顧四周，確定自己與傷患都不受威脅，\n立刻用手或乾淨布料壓在出血點上。'
      },
      {
        'image': 'assets/止血/止血-2.gif',
        'text': '第2步驟：立即撥打 119 \n保持壓力不放，自己或指定旁人立刻撥 119。'
      },
      {
        'image': 'assets/止血/止血-3.gif',
        'text': '第3步驟：覆蓋乾淨布料持續加壓\n拿乾淨紗布或衣物覆蓋在傷口上，\n再次用力壓住，避免血沾手也增強止血效果。'
      },
      {
        'image': 'assets/止血/止血-4.gif',
        'text': '第4步驟：保持加壓至少五分鐘\n不要反覆掀開查看！持續穩定加壓至少5 分鐘。'
      },
      {
        'image': 'assets/止血/止血-5.gif',
        'text':
            '第5步驟：必要時使用止血帶（四肢專用）\n若出血位於手臂或腿且直接加壓無效，\n將止血帶綁在傷口上方 5-7 公分並記下時間。'
      },
      {
        'image': 'assets/止血/止血-6.gif',
        'text': '第6步驟：平躺保暖\n讓傷患仰躺，將受傷肢體略抬高，\n蓋乾淨衣物或毯子防失溫。'
      },
      {
        'image': 'assets/止血/止血-7.gif',
        'text': '第7步驟：持續觀察並等待救援\n在等待救護車期間，隨時注意意識與呼吸；若出現昏迷或惡化，立刻回報 119 更新狀況。'
      },
    ],
    'AED使用教學': [
      {
        'image': 'assets/AED/AED-1.gif',
        'text': '第1步驟：立即打開 AED\n看到 AED，立刻取出並打開保護箱，準備救命。'
      },
      {
        'image': 'assets/AED/AED-2.gif',
        'text': '第2步驟：開機並聽語音\n按下電源鍵，所有後續動作都跟著機器語音指示。'
      },
      {
        'image': 'assets/AED/AED-3.gif',
        'text': '第3步驟：裸露胸壁\n撕開或剪開上衣，確保胸口完全裸露且保持乾燥。'
      },
      {
        'image': 'assets/AED/AED-4.gif',
        'text':
            '第4步驟：貼妥兩片電擊貼片\n第一片貼在左側乳頭上方，具腋下10-15公分處，第二片貼在右側肋骨下方處，兩片成斜對角，貼片中心緊貼皮膚。'
      },
      {
        'image': 'assets/AED/AED-5.gif',
        'text': '第5步驟：連接貼片導線\n把導線插頭插進 AED；如機型貼片已預連接，可略過此步。'
      },
      {
        'image': 'assets/AED/AED-6.gif',
        'text': '第6步驟：分析心律，勿碰患者\n語音提示『分析心律中』時，所有人雙手離開，確認沒人接觸患者。'
      },
      {
        'image': 'assets/AED/AED-7.gif',
        'text': '第7步驟：電擊前清場\nAED 說『建議電擊』時，大聲喊：『大家離開！』再次確認四周無人碰觸。'
      },
      {'image': 'assets/AED/AED-8.gif', 'text': '第8步驟：按下電擊鈕\n按下閃爍的紅色電擊鍵，完成電擊。'},
      {
        'image': 'assets/AED/AED-9.gif',
        'text':
            '第9步驟：立即胸外按壓 2 分鐘\n電擊後立刻開始 CPR：雙手重疊壓在胸骨中央，每分鐘 100–120 下，深度 5–6 公分，持續約 2 分鐘。'
      },
      {
        'image': 'assets/AED/AED-10.gif',
        'text': '第10步驟：AED 每 2 分鐘自動分析心律\n聽到『分析心律』再度暫停按壓；只有在分析心律時才停止 CPR。'
      },
      {
        'image': 'assets/AED/AED-11.gif',
        'text': '第11步驟：持續循環\n重複『分析心律及CPR』循環，直到患者恢復呼吸或救護人員接手。'
      },
    ],
  };

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _player.setReleaseMode(ReleaseMode.stop); // ✅ 播完觸發 onComplete

    // ✅ 只訂閱一次：第一次播完重播一次、第二次播完自動換頁
    _completeSub = _player.onPlayerComplete.listen((_) async {
      if (_playedTimes == 0) {
        // 第一次播完 → 重播（seek + resume 最穩）
        _playedTimes = 1;
        await _player.seek(Duration.zero);
        await Future.delayed(const Duration(milliseconds: 60)); // 緩衝更穩
        await _player.resume();
      } else {
        // 第二次播完 → 下一頁或完成
        _playedTimes = 2;
        _goNextPageOrFinish();
      }
    });

    _steps = aidSteps[widget.type] ?? [];

    // 快取 GIF & 顯示提示 & 播放第一頁音檔
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (var s in _steps) {
        precacheImage(AssetImage(s['image']!), context);
      }
      if (!_hintShown && mounted) {
        _hintShown = true;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('提示：左滑上一頁、右滑下一頁'),
            duration: Duration(seconds: 3),
          ),
        );
      }
      if (_steps.isNotEmpty) _playAudio(0);
    });
  }

  @override
  void dispose() {
    _completeSub?.cancel();
    _player.dispose();
    super.dispose();
  }

  Future<void> _playAudio(int index) async {
    _currentIndex = index;
    _playedTimes = 0; // 新頁面重置次數
    final fileName = '${widget.type}-${index + 1}.mp3';
    final assetPath = 'assets/急救指導語音檔/${widget.type}/$fileName';
    debugPrint('▶ 播放：$assetPath');
    try {
      await _player.stop();
      final relative = assetPath.replaceFirst('assets/', '');
      // 用 setSource + resume，比直接 play 更穩
      await _player.setSource(AssetSource(relative));
      await _player.resume();
    } catch (e) {
      debugPrint('播放失敗：$assetPath\n$e');
    }
  }

  void _goNextPageOrFinish() {
    if (!mounted) return;
    final isLast = _currentIndex >= _steps.length - 1;

    if (!isLast) {
      // 不是最後一步 → 正常下一頁
      _carouselController.nextPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
      );
    } else {
      // 是最後一步 → 直接回到第一步並播放
      _carouselController.animateToPage(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );

      // 補一手：保險起見，等動畫結束後主動播放第 1 步
      // （即便 onPageChanged 會觸發 _playAudio(0)，這樣更穩）
      Future.delayed(const Duration(milliseconds: 320), () {
        if (mounted) _playAudio(0);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${widget.type} 教學')),
      body: CarouselSlider.builder(
        carouselController: _carouselController, // ✅ 正確的控制器
        itemCount: _steps.length,
        options: CarouselOptions(
          height: double.infinity,
          viewportFraction: 1.0,
          enableInfiniteScroll: false,
          onPageChanged: (idx, _) {
            _playAudio(idx);
          },
        ),
        itemBuilder: (_, idx, __) {
          final step = _steps[idx];
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Image.asset(
                  step['image']!,
                  width: double.infinity,
                  height: 300,
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: SingleChildScrollView(
                    child: Text(
                      step['text']!,
                      style: const TextStyle(fontSize: 18, height: 1.4),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  '提示：左滑上一頁、右滑下一頁',
                  style: TextStyle(fontSize: 20, color: Colors.grey),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
