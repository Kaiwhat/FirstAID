import 'package:material_ui/material_ui.dart';

import '/shared/models/step_data.dart';
import '/shared/widgets/step_player.dart';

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

/// -----------------------
/// CPR（成人）
/// -----------------------
final List<StepData> cprAdultSteps = [
  StepData(
    imageAsset: 'assets/CPR(成人)/CPR(成人)-1.gif',
    text: '第1步驟：評估現場與拍肩檢查反應\n確定周遭安全，輕拍雙肩並大聲詢問「你還好嗎？」—若無反應，立即進行下一步。',
    voiceAsset: 'assets/急救指導語音檔/CPR成人/CPR成人-1.mp3',
  ),
  StepData(
    imageAsset: 'assets/CPR(成人)/CPR(成人)-2.gif',
    text: '第2步驟：呼叫救援並取 AED\n立刻撥打 119，同時指定旁人去拿 AED；保持通話供救護人員掌握狀況。',
    voiceAsset: 'assets/急救指導語音檔/CPR成人/CPR成人-2.mp3',
  ),
  StepData(
    imageAsset: 'assets/CPR(成人)/CPR(成人)-3.gif',
    text: '第3步驟：檢查呼吸\n抬下巴、壓額頭，觀察胸口起伏並感受氣流，不超過 10 秒；無正常呼吸或僅喘鳴即開始 CPR。',
    voiceAsset: 'assets/急救指導語音檔/CPR成人/CPR成人-3.mp3',
  ),
  StepData(
    imageAsset: 'assets/CPR(成人)/CPR(成人)-4.gif',
    text: '第4步驟：正確手位定位\n雙手交疊置於兩乳頭連線中央，手臂打直、肩膀垂直對準胸骨。',
    voiceAsset: 'assets/急救指導語音檔/CPR成人/CPR成人-4.mp3',
  ),
  StepData(
    imageAsset: 'assets/CPR(成人)/CPR(成人)-5.gif',
    text: '第5步驟：胸外按壓\n以 100–120 次／分鐘節奏垂直下壓 5–6 公分，每次完全回彈，共 30 下。',
    voiceAsset: 'assets/急救指導語音檔/CPR成人/CPR成人-5.mp3',
  ),
  StepData(
    imageAsset: 'assets/CPR(成人)/CPR(成人)-6.gif',
    text: '第6步驟：開啟氣道\n完成 30 下後，再次仰頭抬顎，捏鼻，準備人工呼吸。',
    voiceAsset: 'assets/急救指導語音檔/CPR成人/CPR成人-6.mp3',
  ),
  StepData(
    imageAsset: 'assets/CPR(成人)/CPR(成人)-7.gif',
    text: '第7步驟：進行人工呼吸\n口對口吹 2 口氣，每口約 1 秒，見胸部輕微上升即可，避免過度充氣。',
    voiceAsset: 'assets/急救指導語音檔/CPR成人/CPR成人-7.mp3',
  ),
  StepData(
    imageAsset: 'assets/CPR(成人)/CPR(成人)-8.gif',
    text: '第8步驟：30：2 循環持續施救\n持續「30次按壓加吹2口氣」循環；若 AED 到場，依語音指示操作，直到患者恢復或專業人員接手。',
    voiceAsset: 'assets/急救指導語音檔/CPR成人/CPR成人-8.mp3',
  ),
];

/// -----------------------
/// CPR（嬰兒）
/// -----------------------
final List<StepData> cprInfantSteps = [
  StepData(
    imageAsset: 'assets/CPR(嬰兒)/CPR(嬰兒)-1.gif',
    text: '第1步驟：評估現場並檢查反應\n確保環境安全，輕拍足底或肩膀並呼喚；若無反應，立即進行下一步。',
    voiceAsset: 'assets/急救指導語音檔/CPR嬰兒/CPR嬰兒-1.mp3',
  ),
  StepData(
    imageAsset: 'assets/CPR(嬰兒)/CPR(嬰兒)-2.gif',
    text: '第2步驟：呼叫救援\n撥打 119，或指派旁人求救並取來 AED。',
    voiceAsset: 'assets/急救指導語音檔/CPR嬰兒/CPR嬰兒-2.mp3',
  ),
  StepData(
    imageAsset: 'assets/CPR(嬰兒)/CPR(嬰兒)-3.gif',
    text: '第3步驟：檢查呼吸\n仰頭微抬下巴，觀察胸腹起伏最多10 秒；若無正常呼吸或僅喘鳴，即刻施救。',
    voiceAsset: 'assets/急救指導語音檔/CPR嬰兒/CPR嬰兒-3.mp3',
  ),
  StepData(
    imageAsset: 'assets/CPR(嬰兒)/CPR(嬰兒)-4.gif',
    text:
        '第4步驟：手指定位與胸外按壓\n以食指加中指置於兩乳頭連線下方胸骨中央。垂直下壓約嬰兒胸厚 1/3，勿超過 6 公分，節奏 100–120 次／分，共30次。',
    voiceAsset: 'assets/急救指導語音檔/CPR嬰兒/CPR嬰兒-4.mp3',
  ),
  StepData(
    imageAsset: 'assets/CPR(嬰兒)/CPR(嬰兒)-5.gif',
    text: '第5步驟：開啟氣道\n再次微仰頭抬顎，準備人工呼吸。',
    voiceAsset: 'assets/急救指導語音檔/CPR嬰兒/CPR嬰兒-5.mp3',
  ),
  StepData(
    imageAsset: 'assets/CPR(嬰兒)/CPR(嬰兒)-6.gif',
    text: '第6步驟：進行人工呼吸\n口對口吹 2 口氣，每口約 1 秒，見胸部輕微上升即可，避免過度充氣。',
    voiceAsset: 'assets/急救指導語音檔/CPR嬰兒/CPR嬰兒-6.mp3',
  ),
  StepData(
    imageAsset: 'assets/CPR(嬰兒)/CPR(嬰兒)-7.gif',
    text: '第7步驟：30：2 循環持續施救\n持續「30次按壓加吹2口氣」循環；若 AED 到場，依語音指示操作，直到患者恢復或專業人員接手。',
    voiceAsset: 'assets/急救指導語音檔/CPR嬰兒/CPR嬰兒-7.mp3',
  ),
];
