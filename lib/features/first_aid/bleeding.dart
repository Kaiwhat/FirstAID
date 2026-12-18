import 'package:material_ui/material_ui.dart';

import '/shared/models/step_data.dart';
import '/shared/widgets/step_player.dart';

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

/// -----------------------
/// 止血
/// -----------------------
final List<StepData> bleedingSteps = [
  StepData(
    imageAsset: 'assets/止血/止血-1.gif',
    text: '第1步驟：確認安全並直接加壓\n環顧四周，確定自己與傷患都不受威脅，立刻用手或乾淨布料壓在出血點上。',
    voiceAsset: 'assets/急救指導語音檔/止血/止血-1.mp3',
  ),
  StepData(
    imageAsset: 'assets/止血/止血-2.gif',
    text: '第2步驟：立即撥打 119 \n保持壓力不放，自己或指定旁人立刻撥 119。',
    voiceAsset: 'assets/急救指導語音檔/止血/止血-2.mp3',
  ),
  StepData(
    imageAsset: 'assets/止血/止血-3.gif',
    text: '第3步驟：覆蓋乾淨布料持續加壓\n拿乾淨紗布或衣物覆蓋在傷口上，再次用力壓住，避免血沾手也增強止血效果。',
    voiceAsset: 'assets/急救指導語音檔/止血/止血-3.mp3',
  ),
  StepData(
    imageAsset: 'assets/止血/止血-4.gif',
    text: '第4步驟：保持加壓至少五分鐘\n不要反覆掀開查看！持續穩定加壓至少5 分鐘。',
    voiceAsset: 'assets/急救指導語音檔/止血/止血-4.mp3',
  ),
  StepData(
    imageAsset: 'assets/止血/止血-5.gif',
    text: '第5步驟：必要時使用止血帶（四肢專用）\n若出血位於手臂或腿且直接加壓無效，將止血帶綁在傷口上方 5-7 公分並記下時間。',
    voiceAsset: 'assets/急救指導語音檔/止血/止血-5.mp3',
  ),
  StepData(
    imageAsset: 'assets/止血/止血-6.gif',
    text: '第6步驟：平躺保暖\n讓傷患仰躺，將受傷肢體略抬高，蓋乾淨衣物或毯子防失溫。',
    voiceAsset: 'assets/急救指導語音檔/止血/止血-6.mp3',
  ),
  StepData(
    imageAsset: 'assets/止血/止血-7.gif',
    text: '第7步驟：持續觀察並等待救援\n在等待救護車期間，隨時注意意識與呼吸；若出現昏迷或惡化，立刻回報 119 更新狀況。',
    voiceAsset: 'assets/急救指導語音檔/止血/止血-7.mp3',
  ),
];
