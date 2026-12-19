# FirstAid+ 緊急醫療助手

FirstAid+ 是一款以緊急醫療救援與第一線急救輔助為核心的 Flutter 行動應用程式，旨在整合緊急事件處理、急救指引、救援任務管理與使用者資訊，提供使用者在緊急情境下更便利的資訊與操作介面。

本專案使用 Flutter 開發，並整合 Firebase、定位服務及地圖相關功能，持續朝模組化與易於維護的軟體架構進行重構。

## 專案功能

### 1. 急救指引
- CPR（心肺復甦術）相關指引
- 第一線急救資訊與操作指引
- 急救相關資訊查詢

### 2. AED 與醫療資源
- AED（自動體外心臟電擊去顫器）查詢功能
- 地圖及相關位置資訊
- 導航與目的地地圖開啟功能

### 3. 定位服務
- 使用者位置取得

### 4. 雙模式介面
- **一般民眾模式（Layperson）**：App 預設首頁，提供止血、AED、CPR、哈姆立克等常用急救入口與即時位置地圖。
- **專業模式（Expert）**：由首頁右上角「切換專業模式」進入，供具備急救訓練的使用者使用。目前提供創傷處置、非創傷處置、頸椎限制及固定、有毒動植物螫咬傷、急產接生等項目選單，各項目內容開發中。

### 5. 專業評估流程（開發中）
- **MPCW**：病患評估流程，依「創傷（Trauma）」與「非創傷（Non-Traumatic）」分流，涵蓋呼吸道、呼吸、循環、神經學評估、全身檢視與生命徵象量測等步驟。
- **CSMR**：脊椎固定（Spine Stabilization）相關指引。

> MPCW 各步驟文字已建立，尚未接入畫面；八大生命徵象與 CSMR 內容尚在開發中。

## 技術使用

| 技術 | 用途 |
|---|---|
| Flutter | 跨平台行動應用程式開發 |
| Dart | 應用程式主要開發語言 |
| Provider | Flutter 狀態管理 |
| Google Maps | 地圖與位置資訊呈現 |
| Location Services | 使用者定位與位置資料取得 |

實際套件版本與依賴項目請以 `pubspec.yaml` 為準。

## 專案架構

本專案目前採用以功能模組為基礎的組織方式（Feature-oriented），並持續進行架構重構，將應用程式入口、初始化流程、功能模組、共用元件與基礎服務逐步分離。

### 目前目錄結構

```text
lib/
├── main.dart
│
├── app/
│   ├── app.dart
│   ├── routes.dart
│   └── navigator.dart
│
├── bootstrap/
│   └── bootstrap.dart
│
├── shared/
│   ├── models/
│   │   └── step_data.dart
│   ├── services/
│   │   └── location/
│   │       └── location_service.dart
│   └── widgets/
│       ├── choose_button.dart
│       ├── square_button.dart
│       ├── step_player.dart
│       └── under_construction.dart
│
└── features/
    ├── layperson/          # 一般民眾模式（預設首頁）
    │   └── home_screen.dart
    │
    ├── expert/             # 專業模式
    │   └── expert_screen.dart
    │
    ├── first_aid/          # 急救指引
    │   ├── bleeding.dart
    │   ├── cpr.dart
    │   └── heimlich.dart
    │
    ├── aed/                # AED 查詢
    │   └── find_aed_page.dart
    │
    ├── MPCW/               # 病患評估流程（開發中）
    │   ├── Shared/
    │   │   ├── breath.dart         # 呼吸評估與給氧
    │   │   ├── cycle.dart          # 循環評估
    │   │   ├── support.dart        # 生命徵象量測與病史詢問
    │   │   └── vital_signs.dart    # 八大生命徵象（開發中）
    │   ├── Trauma/
    │   │   └── airway.dart         # 呼吸道處置
    │   └── Non-Traumatic/
    │       ├── airway.dart         # 呼吸道處置
    │       ├── disability.dart     # 神經學評估（GCS、瞳孔、感覺）
    │       └── exposure.dart       # 全身檢視與傷口處置
    │
    └── CSMR/               # 脊椎固定（開發中）
        └── spine_stabilization.dart
```

### 架構設計原則

- **App Layer**：管理應用程式主體、路由與全域導覽。
- **Bootstrap Layer**：負責應用程式啟動及第三方服務初始化。
- **Shared Layer**：管理跨功能共用的服務（如定位）、資料模型與 UI 元件。
- **Feature Layer**：依功能模組組織程式碼，降低不同功能之間的耦合。

各功能模組依需求逐步拆分為 Data、Presentation 等層，避免 UI、資料處理與業務邏輯集中於單一檔案。

## 開發環境

建議使用以下開發工具：

- Flutter SDK
- Dart SDK
- Android Studio 或 Visual Studio Code
- Android Emulator、iOS Simulator 或實體裝置
- Git

## 安裝與執行

### 1. Clone 專案

```bash
git clone https://github.com/Kaiwhat/FirstAID.git
cd FirstAID
```

### 2. 安裝 Flutter 套件

```bash
flutter pub get
```

### 3. 設定平台權限

依照實際使用的功能，確認 Android 與 iOS 平台權限設定，例如：

- 定位權限
- Google Maps API 設定

相關設定需依照各套件及平台文件完成。

### 4. 執行應用程式

```bash
flutter run
```

## 程式碼品質與維護

建議開發過程遵循以下原則：

- 使用 Dart 官方命名慣例，檔案名稱採用 `snake_case`。
- UI 頁面使用清楚且一致的命名，例如 `*_page.dart` 或 `*_screen.dart`。
- 避免在 `build()` 方法中執行初始化、監聽註冊或其他具有副作用的操作。
- 將服務初始化集中於 Bootstrap 流程。
- 將共用元件與功能專屬元件分開管理。
- 讓各 Feature 保持相對獨立，降低模組之間的直接依賴。
- 重構時優先維持原有功能與行為，再逐步改善架構。

## 後續重構方向

本專案持續改善程式碼架構，預計逐步完成：

- [x] 將應用程式初始化、路由與導覽管理從 `main.dart` 分離。
- [x] 將首頁拆分為一般民眾模式與專業模式，並移入對應 Feature。
- [x] 將跨功能共用服務（定位）與元件集中至 `shared/`。
- [ ] 完成 MPCW、CSMR 專業評估流程內容並接入專業模式。
- [ ] 抽出一般／專業模式首頁的共用版面元件，減少重複程式碼。
- [ ] 將功能模組中的 UI、Controller、Service 與資料模型進一步分離。
- [ ] 建立更容易測試、維護與擴充的 Flutter 專案架構。

## License

WTFPL

---

FirstAid+ — Emergency Medical Assistance & First Aid Support
