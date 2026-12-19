import 'package:material_ui/material_ui.dart';
import '/shared/widgets/under_construction.dart';

class ExpertScreen extends StatefulWidget {
  const ExpertScreen({super.key});

  @override
  State<ExpertScreen> createState() => _ExpertScreenState();
}

class _ExpertScreenState extends State<ExpertScreen> {
  @override
  void initState() {
    super.initState();
  }

  final List<Map<String, dynamic>> items = const [
    {'title': '創傷處置', 'subtitle': '創傷處置', 'icon': Icons.lock},
    {'title': '非創傷處置', 'subtitle': '非創傷處置', 'icon': Icons.lock},
    {'title': '頸椎限制及固定', 'subtitle': '七種頸椎限制及固定法操作', 'icon': Icons.lock},
    {'title': '有毒動植物螫咬傷', 'subtitle': '植物、昆蟲、動物、蛇咬傷處置', 'icon': Icons.lock},
    {'title': '急產接生', 'subtitle': '接生流程及注意事項', 'icon': Icons.lock},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("專家模式"),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: ListView.separated(
        itemCount: items.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final item = items[index];
          return ListTile(
            leading: Icon(item['icon']), // 左側圖示（不需要可拿掉）
            title: Text(item['title']), // 主標題
            subtitle: Text(item['subtitle']), // 副標題（不需要可拿掉）
            trailing: const Icon(Icons.chevron_right), // 右側跳轉箭頭
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => UnderConstructionPage(),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
