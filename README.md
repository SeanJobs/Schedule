# 課程表

給大學生用的課程表 app：沒有廣告、不用帳號，資料預設只存在手機裡。用 Flutter 開發，以 Android 為先。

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

## 雲端備份

預設關閉。開啟後，課表會放進 Android 系統備份，存到使用者自己的 Google 帳號。規則在 `android/app/src/main/res/xml/`。

## 下載 APK

到 **Actions** 分頁打開最新一次成功的 **Build**，在頁面底部的 **Artifacts** 下載 `schedule-apk`，解壓縮後就是 APK。

## 程式在哪裡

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
| `.github/scripts/emulator_check.py` | 在模擬器裡走一次完整流程 |

## 簽章

正式的 APK 用固定金鑰簽章，新版才能直接覆蓋舊版。金鑰放在 GitHub Secrets（`ANDROID_KEYSTORE_BASE64`、`ANDROID_KEYSTORE_PASSWORD`），絕對不能放進儲存庫。金鑰遺失後就無法再發佈能覆蓋更新的版本。
