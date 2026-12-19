import 'package:material_ui/material_ui.dart';

class ChooseButton extends StatelessWidget {
  final String label;
  final Color color;
  final String asset;
  final VoidCallback onTap;
  final String remark;

  const ChooseButton({
    super.key,
    required this.label,
    required this.color,
    this.asset = '',
    required this.onTap,
    this.remark = '',
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        padding: EdgeInsets.zero,
        minimumSize: const Size(double.infinity, double.infinity),
      ),
      onPressed: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (asset.isNotEmpty) Image.asset(asset, width: 100, height: 100),
          const SizedBox(height: 20),
          Text(
            label,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            remark,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
