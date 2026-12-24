# 五子棋 · Gomoku

[繁體中文](#繁體中文) · [English](#english)

## 繁體中文

使用 Flutter 製作的 15×15 五子棋遊戲，可以挑戰內建的電腦對手，也可以雙人在同一台裝置上對弈。

### 功能

- **單人挑戰 AI**：玩家執黑子先下，電腦執白子。
- **AI 等級**：可選擇「新手」、「普通」、「大師」。
  - 新手：有 70% 機率隨機落子。
  - 普通／大師：依四個方向的連線與空位計算每個空格的進攻與防守分數，並稍微偏好靠近棋盤中央的位置；大師會提高防守分數的權重。
- **雙人對弈**：黑子與白子輪流落子。
- **勝負判定**：橫、直、斜任一方向連成五子即獲勝。
- **重新開始**：清空棋盤並回到開局狀態。
- 電腦對手的邏輯全部在 `lib/main.dart` 內實作，不會連線到任何外部 AI 服務。

### 專案結構

```
lib/main.dart        遊戲畫面、規則與電腦對手
test/widget_test.dart 預設的 Flutter 測試（目前無法通過，見下方說明）
pubspec.yaml         套件設定
android/ ios/ linux/ macos/ web/ windows/   各平台的專案檔
```

### 執行

需要安裝 [Flutter](https://docs.flutter.dev/get-started/install)（`pubspec.yaml` 要求 Dart SDK `>=3.2.0 <4.0.0`）。

```sh
flutter pub get
flutter run
```

### 已知問題

- `test/widget_test.dart` 仍是 Flutter 範本的計數器測試，匯入的套件名稱 `gomoku_gemini_ai` 與 `pubspec.yaml` 的 `gomoku_gemini` 不一致，而且使用了不存在的 `MyApp`，因此 `flutter test` 目前會失敗。
- `pubspec.yaml` 宣告了 `google_generative_ai`，但程式碼中沒有使用。
- 本專案目前沒有授權條款（LICENSE）。

## English

A 15×15 Gomoku (five in a row) game built with Flutter. You can play against the built-in computer opponent or play two players on the same device.

### Features

- **Play against the AI**: the player is black and moves first; the computer is white.
- **AI levels**: choose 新手 (beginner), 普通 (normal) or 大師 (master).
  - Beginner: makes a random move 70% of the time.
  - Normal / master: scores each empty cell by lines and open ends in four directions for attack and defense, with a small preference for cells near the center; master gives defense a higher weight.
- **Two-player mode**: black and white take turns.
- **Win detection**: five in a row horizontally, vertically or diagonally wins.
- **Restart**: clears the board and returns to the starting state.
- The computer opponent is implemented entirely in `lib/main.dart` and does not call any external AI service.

### Project structure

```
lib/main.dart        Game UI, rules and computer opponent
test/widget_test.dart Default Flutter test (currently failing, see below)
pubspec.yaml         Package configuration
android/ ios/ linux/ macos/ web/ windows/   Platform project files
```

### Run

Requires [Flutter](https://docs.flutter.dev/get-started/install) (`pubspec.yaml` requires Dart SDK `>=3.2.0 <4.0.0`).

```sh
flutter pub get
flutter run
```

### Known issues

- `test/widget_test.dart` is still the Flutter template counter test. It imports `gomoku_gemini_ai`, which does not match `gomoku_gemini` in `pubspec.yaml`, and it uses `MyApp`, which does not exist, so `flutter test` currently fails.
- `pubspec.yaml` declares `google_generative_ai`, but the code does not use it.
- This repository does not have a license yet.
