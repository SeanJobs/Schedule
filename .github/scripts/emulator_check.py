#!/usr/bin/env python3
"""在已開機的模擬器裡實際操作 app，任何一步找不到該有的畫面就失敗。

匯入流程用 test/fixtures/school 裡的假教務系統，不會連到真的學校。
"""
import pathlib
import re
import subprocess
import time
import xml.etree.ElementTree as ET

APP = "io.github.seanjobs.schedule"
SHOTS = pathlib.Path("screenshots")
SHOTS.mkdir(exist_ok=True)
DUMP = "/sdcard/window_dump.xml"
# 課表上也有「設定開學日期」，不能點到那個。
SETTINGS_TAB = r"^(設定(?!開學)|Settings)"


def adb(*args, check=True, binary=False):
    result = subprocess.run(["adb", *args], capture_output=True, timeout=120)
    if check and result.returncode:
        raise SystemExit(f"adb {args} 失敗：{result.stderr.decode()}")
    return result.stdout if binary else result.stdout.decode(errors="replace")


def shell(command, check=True):
    return adb("shell", command, check=check)


def nodes():
    """目前畫面上每個元件的文字和位置。"""
    shell(f"rm -f {DUMP}; uiautomator dump {DUMP}", check=False)
    text = shell(f"cat {DUMP}", check=False)
    if "<hierarchy" not in text:
        return []
    found = []
    for node in ET.fromstring(text[text.index("<?xml"):]).iter("node"):
        label = " ".join(
            filter(None, (node.get("text"), node.get("content-desc"), node.get("hint")))
        )
        x1, y1, x2, y2 = map(int, re.findall(r"\d+", node.get("bounds")))
        found.append((label, node.get("class"), (x1 + x2) // 2, (y1 + y2) // 2))
    return found


def clear_system_dialogs(screen):
    """模擬器很慢，系統介面或桌面常跳出「isn't responding」擋住 app。"""
    title = next((n[0] for n in screen if "isn't responding" in n[0]), None)
    if title is None:
        return False
    if re.search("Timetable|課程表|课程表", title):
        raise SystemExit(f"app 沒有回應：{title}")
    # 系統介面要等它恢復；桌面之類的直接關掉，不然會一直跳出來。
    button = "Wait" if "System UI" in title else "Close app"
    print(f"{title}，按「{button}」")
    for label, _, x, y in screen:
        if label == button:
            shell(f"input tap {x} {y}")
    time.sleep(3)
    return True


def back_to_app():
    """被桌面搶走畫面時切回 app。app 自己閃退的話直接失敗。"""
    crashes = shell("logcat -b crash -d", check=False)
    if APP in crashes:
        raise SystemExit(f"app 閃退了：\n{crashes}")
    focus = shell("dumpsys window | grep mCurrentFocus", check=False)
    if APP not in focus and "Not Responding" not in focus:
        print(f"切回 app：{focus.strip()}")
        shell(f"am start -W -n {APP}/.MainActivity")
        time.sleep(3)


def wait_until_idle():
    """剛開機時系統很忙，等負載降下來再開始。"""
    for _ in range(24):
        load = float(shell("cat /proc/loadavg").split()[0])
        if load < 4:
            break
        time.sleep(5)
    print(f"系統負載 {load}")


def find(pattern, timeout=60, cls=None):
    deadline = time.time() + timeout
    screen = []
    while time.time() < deadline:
        screen = nodes()
        if clear_system_dialogs(screen):
            continue
        for label, kind, x, y in screen:
            if re.search(pattern, label) and (cls is None or cls in kind):
                return x, y
        back_to_app()
        time.sleep(1)
    snap("failed")
    raise SystemExit(f"找不到「{pattern}」，畫面上有：{[n[0] for n in screen if n[0]]}")


def tap(pattern, **options):
    x, y = find(pattern, **options)
    print(f"點「{pattern}」({x}, {y})")
    shell(f"input tap {x} {y}")
    time.sleep(2)


def snap(name):
    (SHOTS / f"{name}.png").write_bytes(
        adb("exec-out", "screencap", "-p", binary=True)
    )


def launch():
    shell(f"am start -W -n {APP}/.MainActivity")
    time.sleep(4)


def main():
    sdk = int(shell("getprop ro.build.version.sdk"))
    shell("settings put system screen_off_timeout 1800000")
    shell("svc power stayon true")
    adb("install", "app-release.apk")
    if sdk >= 33:
        shell(f"cmd locale set-app-locales {APP} --locales zh-Hant-TW")
    wait_until_idle()
    launch()
    find("^(手動排課|Add Manually)$")
    snap("01-empty")

    # 匯入：故意不寫 http://，確認會從 https 自動改試 http。
    tap("^(從教務系統匯入|Import from School)$")
    tap("", cls="EditText")
    shell("input text 10.0.2.2:8000")
    tap("^(打開|Open)$")
    tap("我的课表")
    find("程序设计")
    snap("02-school-page")
    tap("^(匯入這一頁|Import This Page)$")
    find("高等数学")
    snap("03-review")
    tap("^(加入課表|Add to Timetable)$")

    # 週課表：單週有體育，滑到第 2 週換成形勢與政策。
    find("体育, 体育馆")
    snap("04-week-1")
    shell("input swipe 900 1500 150 1500 250")
    time.sleep(2)
    find("形势与政策")
    snap("05-week-2")
    tap("^(今天|Today)$")

    x, y = find("^(第 2 節|Period 2), ")
    shell(f"input swipe {x} {y} {x} {y} 1000")
    time.sleep(1)
    snap("06-period-time")
    shell("input tap 700 1700")
    time.sleep(1)

    tap("^(月曆|Calendar)")
    snap("07-month")
    tap(SETTINGS_TAB)
    snap("08-settings")
    tap("^(深色|Dark)$")
    snap("09-settings-dark")

    # 關掉重開，課表和主題都要還在。
    shell(f"am force-stop {APP}")
    launch()
    find("高等数学")
    snap("10-reopened-dark")

    if sdk == 34:
        check_backup()
    print("全部通過")


def check_backup():
    """開啟雲端備份，移除 app 再重裝，課表要自動回來。用模擬器內建的測試備份服務。"""
    tap(SETTINGS_TAB)
    shell("input swipe 540 1700 540 700 400")
    time.sleep(2)
    # 要點右邊的開關，點文字不會切換。
    _, y = find("^(備份到系統雲端|Back Up to System Cloud)")
    shell(f"input tap 950 {y}")
    time.sleep(3)
    snap("11-backup-on")
    shell("bmgr enable true")
    shell("bmgr transport com.android.localtransport/.LocalTransport")
    shell("settings put secure backup_local_transport_parameters 'is_encrypted=true'")
    result = shell(f"bmgr backupnow {APP}")
    print(result)
    if f"{APP} with result: Success" not in result:
        raise SystemExit("備份沒有成功")
    adb("uninstall", APP)
    adb("install", "app-release.apk")
    launch()
    find("高等数学")
    snap("12-restored")
    print("雲端備份還原成功")


main()
