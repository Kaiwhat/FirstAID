import 'package:material_ui/material_ui.dart';

class UnderConstructionPage extends StatelessWidget {
  const UnderConstructionPage({
    super.key,
    this.title = '',
    this.subtitle = '此功能正在積極開發中，敬請期待。',
    this.showBackButton = true,
  });

  final String title;
  final String subtitle;
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.construction_rounded, size: 72),
              const SizedBox(height: 16),
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (showBackButton) ...[
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: const Text('返回上一頁'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
