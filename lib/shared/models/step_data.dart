/// =====================================================
/// 通用資料模型
/// =====================================================
class StepData {
  final String imageAsset; // 上方圖片（gif / png）
  final String text; // 下方步驟文字（支援多行）
  final String voiceAsset; // 對應語音（assets/xxx.mp3）
  final bool play; // 是否播放語音（預設 false，僅在 CPR 節拍器頁面使用）
  const StepData(
      {required this.imageAsset,
      required this.text,
      required this.voiceAsset,
      this.play = false});
}
