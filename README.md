# 課程表

給大學生用的課程表 app：沒有廣告、不用帳號，資料只存在手機裡。用 Flutter 開發，以 Android 為先。

目前在第 1 階段：有 Apple 風格的週課表畫面和範例課程，還不能自己新增課程。

## 進度

- [x] 第 1 階段：空白週課表，GitHub 自動編譯 APK
- [ ] 第 2 階段：新增、編輯、刪除課程，單雙週，今日和本週視圖
- [ ] 第 3 階段：配色、深色模式、衝堂提示、匯出 `.ics`
- [ ] 第 4 階段：同學試用、公開發佈

## 下載 APK

到 **Actions** 分頁打開最新一次成功的 **Build**，在頁面底部的 **Artifacts** 下載 `schedule-apk`，解壓縮後就是 APK。

## 程式在哪裡

| 檔案 | 內容 |
|---|---|
| `lib/main.dart` | app 入口 |
| `lib/palette.dart` | 淺色、深色模式的所有顏色 |
| `lib/layout.dart` | 共用的間距和圓角 |
| `lib/week_page.dart` | 週課表畫面 |
| `lib/week_strip.dart` | 頂部的日期列 |
| `lib/day_part_card.dart` | 上午、下午、晚上的卡片和課程色塊 |
| `lib/course.dart` | 課程資料的格式、節數和範例課程 |
| `lib/week.dart` | 計算一週有哪七天 |
| `test/` | 自動測試 |
| `tool/preview_test.dart` | 把畫面算成預覽圖 |
| `.github/workflows/build.yml` | GitHub 編譯 APK 的步驟 |
