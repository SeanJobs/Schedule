#!/usr/bin/env bash
# 在已開機的模擬器裡安裝 app，截下空白、淺色和深色的課表。
set -euo pipefail
app=io.github.seanjobs.schedule
mkdir -p screenshots

# 等到 app 連續三次都在最上層。模擬器剛開機很慢，系統介面或桌面常跳出
# 「isn't responding」蓋住畫面，要先清掉。我們自己的 app 沒回應則直接失敗。
wait_for_app() {
  local stable=0 focus
  for _ in $(seq 40); do
    focus=$(adb shell dumpsys window | grep mCurrentFocus || true)
    case $focus in
      *"Not Responding: $app"*)
        echo "app 沒有回應：$focus"
        return 1
        ;;
      *'Not Responding: com.android.systemui'*)
        echo "關掉系統視窗：$focus"
        adb shell input tap 320 1364 # 「Wait」
        stable=0
        ;;
      *'Not Responding'*)
        echo "關掉桌面：$focus"
        adb shell input tap 320 1236 # 「Close app」
        adb shell am start -W -n "$app/.MainActivity"
        stable=0
        ;;
      *"$app"*)
        stable=$((stable + 1))
        if [ "$stable" -ge 3 ]; then return 0; fi
        ;;
      *) stable=0 ;;
    esac
    sleep 2
  done
  echo "app 沒有在最上層：$focus"
  return 1
}

snap() {
  wait_for_app
  adb exec-out screencap -p > "screenshots/$1.png"
}

adb shell settings put system screen_off_timeout 1800000
adb shell svc power stayon true
adb install app-release.apk
sleep 30 # 讓剛開機的系統先忙完
adb shell am start -W -n "$app/.MainActivity"
snap 1-empty
adb shell input tap 540 880 # 「載入範例」按鈕
sleep 2
snap 2-week-light
adb shell input swipe 540 1800 540 1100 600
sleep 2
snap 3-week-scrolled
adb shell cmd uimode night yes
# Android 10 的模擬器不接受這個指令，截出來仍是淺色，所以略過。
if adb shell cmd uimode night | grep -q yes; then
  sleep 8
  snap 4-week-dark
else
  echo '這個模擬器無法切換深色模式，略過深色截圖'
fi
