import 'package:material_ui/material_ui.dart';

import '/shared/widgets/step_player.dart';
import '/shared/models/step_data.dart';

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

/// -----------------------
/// 哈姆立克（成人）
/// -----------------------
final List<StepData> heimlichAdultSteps = [
  StepData(
    imageAsset: 'assets/哈姆立克(成人)/哈姆立克(成人)-1.gif',
    text: '第一步驟：觀察重度哽塞徵兆\n看看他是否呼吸困難、完全無聲、臉色發紫。只要符合，就代表是嚴重哽塞，必須立刻處理。',
    voiceAsset: 'assets/急救指導語音檔/哈姆立克成人/哈姆立克成人-1.mp3',
  ),
  StepData(
    imageAsset: 'assets/哈姆立克(成人)/哈姆立克(成人)-2.gif',
    text: '第二步驟：立即求援\n馬上撥打一一九，或指定現場旁人去求救，爭取救護車到場時間。',
    voiceAsset: 'assets/急救指導語音檔/哈姆立克成人/哈姆立克成人-2.mp3',
  ),
  StepData(
    imageAsset: 'assets/哈姆立克(成人)/哈姆立克(成人)-3.gif',
    text: '第三步驟：站穩弓箭步\n走到患者背後，前腳穿過雙腿，後腳撐穩，身體貼住他的背部，讓兩人都站得穩。',
    voiceAsset: 'assets/急救指導語音檔/哈姆立克成人/哈姆立克成人-3.mp3',
  ),
  StepData(
    imageAsset: 'assets/哈姆立克(成人)/哈姆立克(成人)-4.gif',
    text: '第四步驟：拳頭與手臂定位\n握拳，拇指朝內，拳眼放在肚臍上方正中線；另一手包住拳頭，確保施力點正確。',
    voiceAsset: 'assets/急救指導語音檔/哈姆立克成人/哈姆立克成人-4.mp3',
  ),
  StepData(
    imageAsset: 'assets/哈姆立克(成人)/哈姆立克(成人)-5.gif',
    text: '第五步驟：向後上擠壓，反覆施作\n用力、快速，朝後上方擠壓腹部；一下接一下，直到異物噴出或他失去意識。',
    voiceAsset: 'assets/急救指導語音檔/哈姆立克成人/哈姆立克成人-5.mp3',
  ),
  StepData(
    imageAsset: 'assets/哈姆立克(成人)/哈姆立克(成人)-6.gif',
    text:
        '第六步驟：若異物未排除，小心仰躺等待救護人員\n若異物仍卡住，他會漸漸癱軟。托住腋下，向後撤步，把他慢慢放成仰躺，保持氣道暢通，等救護人員接手。',
    voiceAsset: 'assets/急救指導語音檔/哈姆立克成人/哈姆立克成人-6.mp3',
  ),
];

/// -----------------------
/// 哈姆立克（嬰兒）
/// -----------------------
final List<StepData> heimlichInfantSteps = [
  StepData(
    imageAsset: 'assets/哈姆立克(嬰兒)/哈姆立克(嬰兒)-1.gif',
    text: '第一步驟：辨識哽塞並立即呼救\n觀察嬰兒是否無聲哭泣、臉唇發紫，或努力吸氣卻沒有聲音。只要出現這些嚴重哽塞徵兆，就立刻撥打一一九。',
    voiceAsset: 'assets/急救指導語音檔/哈姆立克嬰兒/哈姆立克嬰兒-1.mp3',
  ),
  StepData(
    imageAsset: 'assets/哈姆立克(嬰兒)/哈姆立克(嬰兒)-2.gif',
    text: '第二步驟：面朝下托住嬰兒，頭低於身體\n讓嬰兒橫躺在前臂上，臉朝下、頭低於身體，用另一手托住下顎和胸口，保持呼吸道暢通。',
    voiceAsset: 'assets/急救指導語音檔/哈姆立克嬰兒/哈姆立克嬰兒-2.mp3',
  ),
  StepData(
    imageAsset: 'assets/哈姆立克(嬰兒)/哈姆立克(嬰兒)-3.gif',
    text: '第三步驟：背部拍擊 5 次\n手掌根對準兩肩胛骨之間，快速向內拍擊五下；每一下後都留意異物是否吐出。',
    voiceAsset: 'assets/急救指導語音檔/哈姆立克嬰兒/哈姆立克嬰兒-3.mp3',
  ),
  StepData(
    imageAsset: 'assets/哈姆立克(嬰兒)/哈姆立克(嬰兒)-4.gif',
    text: '第四步驟：翻面壓胸 5 次\n穩定翻轉嬰兒，面朝上仍保持頭低。以兩指按在兩乳頭連線中點下方一指寬處，垂直下壓約 2.5 公分，共五次。',
    voiceAsset: 'assets/急救指導語音檔/哈姆立克嬰兒/哈姆立克嬰兒-4.mp3',
  ),
  StepData(
    imageAsset: 'assets/哈姆立克(嬰兒)/哈姆立克(嬰兒)-5.gif',
    text: '第五步驟：檢查異物是否排出\n輕輕撥開嘴唇，僅用目視確認；如看見異物，側身倒出，不要盲目挖取。',
    voiceAsset: 'assets/急救指導語音檔/哈姆立克嬰兒/哈姆立克嬰兒-5.mp3',
  ),
  StepData(
    imageAsset: 'assets/哈姆立克(嬰兒)/哈姆立克(嬰兒)-6.gif',
    text: '第六步驟：重複拍背與壓胸\n若異物仍未排出，在拍背五下與壓胸五下之間反覆交替，直到異物清除或救護人員接手。',
    voiceAsset: 'assets/急救指導語音檔/哈姆立克嬰兒/哈姆立克嬰兒-6.mp3',
  ),
];
