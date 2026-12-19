import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '/features/first_aid/bleeding.dart';
import '/features/first_aid/heimlich.dart';
import '/features/expert/expert_screen.dart';
import '/shared/services/location/location_service.dart';

import 'package:test1/shared/widgets/square_button.dart';

import '/features/first_aid/cpr.dart';
import '/features/aed/find_aed_page.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  LatLng position = LatLng(25.021740778495772, 121.53511557424564);

  void _onMapCreated(GoogleMapController controller) {}

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("FirstAID"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: <Widget>[
          Padding(
              padding: const EdgeInsets.only(right: 12.0),
              child: Center(
                  child: FilledButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ExpertScreen(),
                    ),
                  );
                },
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.blue,
                ),
                child: const Text('切換專業模式'),
              ))),
        ],
      ),
      body: Column(
        children: [
          // 上半部，顯示 4 個正方形按鈕
          Expanded(
            flex: 4,
            child: LayoutBuilder(builder: (context, constraints) {
              final totalWidth = constraints.maxWidth;
              final totalHeight = constraints.maxHeight;

              // 調整這些參數看看外觀（padding 與 spacing）
              final horizontalPadding =
                  24.0; // left+right padding inside this area
              final verticalPadding =
                  12.0; // top+bottom padding inside this area
              final crossAxisSpacing = 10.0;
              final mainAxisSpacing = 10.0;

              // 每個 tile 寬/高 (2 columns, 2 rows)
              final tileWidth =
                  (totalWidth - horizontalPadding - crossAxisSpacing) / 2;
              final tileHeight =
                  (totalHeight - verticalPadding - mainAxisSpacing) / 2;

              // 避免極端值：clamp 一下 ratio
              double childAspectRatio =
                  tileWidth / (tileHeight <= 0 ? 1 : tileHeight);
              childAspectRatio = childAspectRatio.clamp(0.45, 2.5);
              return Stack(
                alignment: Alignment.center,
                children: [
                  GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: mainAxisSpacing,
                    crossAxisSpacing: crossAxisSpacing,
                    childAspectRatio: childAspectRatio,
                    padding: const EdgeInsets.all(16),
                    shrinkWrap: false,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      // 左上：內角在右下（朝中心）
                      SquareButton(
                        text: '大量出血 / 止血',
                        color: const Color.fromRGBO(248, 216, 216, 1),
                        icon: Icons.bloodtype,
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const BleedingScreen(),
                            ),
                          );
                        },
                      ),
                      // 右上：內角在左下
                      SquareButton(
                        text: '尋找 AED',
                        color: const Color.fromRGBO(204, 246, 197, 1),
                        icon: Icons.place,
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    AedMapPage(position: position)),
                          );
                        },
                      ),
                      // 左下：內角在右上
                      SquareButton(
                        text: '無呼吸 / CPR',
                        color: const Color.fromRGBO(195, 236, 246, 1),
                        icon: Icons.favorite,
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => CPRSelectionScreen()),
                          );
                        },
                      ),
                      // 右下：內角在左上
                      SquareButton(
                        text: '哈姆立克急救',
                        color: const Color.fromRGBO(255, 231, 165, 1),
                        icon: Icons.accessibility,
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    HeimlichSelectionScreen()),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              );
            }),
          ),
          Expanded(
            flex: 3,
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
              child: FutureBuilder<Map<String, String>?>(
                future: LocationService.getLatLngString(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (!snapshot.hasData || snapshot.data == null) {
                    return const Center(child: Text('無法取得位置'));
                  }

                  final lat = double.parse(snapshot.data!['lat']!);
                  final lng = double.parse(snapshot.data!['lng']!);
                  position = LatLng(lat, lng);

                  return ClipRRect(
                    borderRadius: BorderRadius.circular(8.0),
                    child: GoogleMap(
                      onMapCreated: _onMapCreated,
                      liteModeEnabled: true,
                      myLocationEnabled: true,
                      myLocationButtonEnabled: true,
                      buildingsEnabled: false,
                      tiltGesturesEnabled: false,
                      initialCameraPosition: CameraPosition(
                        target: position,
                        zoom: 18,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
