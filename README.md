<div align="center">

<img src="docs/icon.png" width="128" alt="課程表的圖標">

# 課程表

給大學生用的課程表 app：沒有廣告、不用帳號，資料預設只存在手機裡。

[![Build](https://github.com/SeanJobs/Schedule/actions/workflows/build.yml/badge.svg)](https://github.com/SeanJobs/Schedule/actions/workflows/build.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-0173FD)](LICENSE)

[下載](https://github.com/SeanJobs/Schedule/releases/latest) · [功能](#功能) · [匯入課表](#教務系統匯入) · [參與開發](#開發)

</div>

| 週課表 | 深色模式 | 月曆 | 自訂顏色 |
|:---:|:---:|:---:|:---:|
| <img src="docs/week.png" width="200" alt="週課表，課程以色塊排在一週的格子裡"> | <img src="docs/week-dark.png" width="200" alt="深色模式的週課表"> | <img src="docs/month.png" width="200" alt="月曆，下方列出當天的課"> | <img src="docs/color.png" width="200" alt="用滑桿調整課程顏色"> |

**English**: A clean, ad-free class timetable for university students. No account needed, and your data stays on your phone by default. Built with Flutter for Android, available in Traditional Chinese, Simplified Chinese and English.

## 下載

到 [Releases](https://github.com/SeanJobs/Schedule/releases/latest) 下載 APK，在 Android 手機上打開就能安裝。第一次安裝時，系統會請你允許安裝未知來源的應用程式。

## 功能

- **週課表**：左右滑動換週，標題顯示第幾週；長按左邊的節數會顯示那一節的時間
- **月曆**：看整個月，點一天列出當天的課
- **手動排課**：點空格或右上角的加號，可設定教室、老師、節次、上課週次和自訂顏色
- **從教務系統匯入**：在 app 裡打開學校網頁，自己登入後讀取課表
- **設定**：學期、每節上課時間（可自動推算）、跟隨系統／淺色／深色、雲端備份
- **語言**：跟著系統，支援繁體中文、簡體中文和英文

## 教務系統匯入

支援正方（新版、舊版）、強智，以及一般的「星期 × 節次」課表表格。解析程式在 `lib/import/timetable_parser.dart`，樣本在 `test/timetable_parser_test.dart`。目前只用仿照的樣本測過，還需要各校真實頁面驗證。

使用者直接在學校的網頁登入，app 不讀取也不儲存帳號密碼，離開匯入畫面就清除登入狀態。

### 匯入失敗了？

歡迎開 [Issue](https://github.com/SeanJobs/Schedule/issues)，附上學校名稱、教務系統網址，以及課表頁的截圖。Issue 是公開的，請先遮住姓名和學號，也不要附上帳號密碼。

## 雲端備份

預設關閉。開啟後，課表會放進 Android 系統備份，存到使用者自己的 Google 帳號。規則在 `android/app/src/main/res/xml/`。

## 開發

需要 Flutter 3.50.4。

```bash
flutter pub get
flutter run
```

送出修改前，先確認這三項都通過：

```bash
dart format lib test tool
flutter analyze
flutter test
```

推送到 `main` 後，GitHub Actions 會自動檢查並編譯 APK。

### 程式在哪裡

| 位置 | 內容 |
|---|---|
| `lib/model/` | 課程、節次、週次和日期的計算 |
| `lib/store/` | 資料的修改與存檔 |
| `lib/import/` | 從網頁讀出課表 |
| `lib/pages/` | 每個畫面 |
| `lib/widgets/` | 共用元件和顏色 |
| `lib/l10n/strings.dart` | 三種語言的文字 |
| `test/` | 自動測試 |
| `tool/preview_test.dart` | 把畫面算成預覽圖 |
| `tool/make_icon.py` | 產生 app 圖標 |
| `.github/scripts/emulator_check.py` | 在模擬器裡走一次完整流程 |

### 簽章

正式的 APK 用固定金鑰簽章，新版才能直接覆蓋舊版。金鑰放在 GitHub Secrets（`ANDROID_KEYSTORE_BASE64`、`ANDROID_KEYSTORE_PASSWORD`），絕對不能放進儲存庫。金鑰遺失後就無法再發佈能覆蓋更新的版本。

自己編譯時不需要這把金鑰，會改用測試簽章。

## 未來計畫

未來可能推出 iOS 版並上架 App Store，打算採用一次買斷，用來支持開發。Android 版會繼續在 GitHub 免費提供，源碼也維持公開。

## 製作

由 [SeanJobs](https://github.com/SeanJobs) 構思與設計需求，與 Claude（Anthropic 的 AI，透過 [Claude Code](https://claude.com/claude-code)）共同開發。

## 授權

[MIT](LICENSE)
