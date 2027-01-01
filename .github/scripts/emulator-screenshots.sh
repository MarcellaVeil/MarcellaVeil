#!/usr/bin/env bash
# Tunggu boot penuh + launcher siap
adb wait-for-device
for i in $(seq 1 60); do
  B=$(adb shell getprop sys.boot_completed | tr -d '\r')
  [ "$B" = "1" ] && break
  sleep 5
done
sleep 20
adb shell settings put global window_animation_scale 0
adb shell settings put global transition_animation_scale 0
adb shell settings put global animator_duration_scale 0
# Fungsi: tutup dialog ANR ("isn't responding") bila muncul
dismiss_anr() {
  for n in 1 2 3 4 5 6; do
    adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1 || true
    adb pull /sdcard/ui.xml ui.xml >/dev/null 2>&1 || true
    if grep -qi "responding" ui.xml 2>/dev/null; then
      echo "Dialog ANR terdeteksi, menutupnya"
      XY=$(python3 - <<'PY'
import re
x=open('ui.xml',encoding='utf-8',errors='ignore').read()
for label in ('Wait','Close app','Tunggu','Tutup'):
    m=re.search(r'text="'+label+r'"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"',x)
    if m:
        a,b,c,d=map(int,m.groups()); print((a+c)//2,(b+d)//2); break
PY
)
      if [ -n "$XY" ]; then adb shell input tap $XY; else adb shell input keyevent 4; fi
      sleep 5
    else
      break
    fi
  done
}
# Fungsi: tap elemen berdasarkan teks persis
tap_text() {
  adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1 || true
  adb pull /sdcard/ui.xml ui.xml >/dev/null 2>&1 || true
  XY=$(python3 - "$1" <<'PY'
import re,sys
label=sys.argv[1]
x=open('ui.xml',encoding='utf-8',errors='ignore').read()
m=re.search(r'text="'+re.escape(label)+r'"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"',x)
if m:
    a,b,c,d=map(int,m.groups()); print((a+c)//2,(b+d)//2)
PY
)
  if [ -n "$XY" ]; then echo "Tap '$1' di $XY"; adb shell input tap $XY; return 0; fi
  echo "Teks '$1' tidak ditemukan"; return 1
}
shot() {
  # Perkuat: tutup ANR + pastikan aplikasi di foreground sebelum tiap screenshot
  dismiss_anr
  F=$(adb shell dumpsys window windows | grep -i mCurrentFocus || true)
  echo "Focus sebelum $1: $F"
  if ! echo "$F" | grep -q com.marcellaveil.app; then
    echo "Aplikasi tidak di foreground, relaunch"
    adb shell monkey -p com.marcellaveil.app -c android.intent.category.LAUNCHER 1 || true
    sleep 6
    dismiss_anr
  fi
  adb exec-out screencap -p > "$1" || true; ls -lh "$1" || true
}
shot_splash() { dismiss_anr; adb exec-out screencap -p > "$1" || true; ls -lh "$1" || true; }
ensure_foreground() {
  for n in 1 2 3; do
    dismiss_anr
    F=$(adb shell dumpsys window windows | grep -i mCurrentFocus || true)
    echo "Focus: $F"
    echo "$F" | grep -q com.marcellaveil.app && return 0
    adb shell monkey -p com.marcellaveil.app -c android.intent.category.LAUNCHER 1 || true
    sleep 8
  done
}
dismiss_anr
adb install -r marcellaveil.apk || adb install --abi arm64-v8a -r marcellaveil.apk || true
adb shell am force-stop com.marcellaveil.app || true
sleep 2
dismiss_anr
adb shell monkey -p com.marcellaveil.app -c android.intent.category.LAUNCHER 1 || true
sleep 1
shot_splash screenshot-01-splash-booting.png
sleep 2
shot_splash screenshot-01b-splash-booting.png
sleep 12
ensure_foreground
shot screenshot-02-utama-pesan.png
# Tab Claude
tap_text "Claude" || adb shell input tap 800 430
sleep 4
shot screenshot-02b-tab-claude.png
tap_text "Semua" || true
sleep 3
# Halaman Akun dulu (menu tambah akun ada di sana)
tap_text "Akun" || adb shell input tap 540 2220
sleep 4
shot screenshot-04-akun-platform.png
# Menu tambah akun
tap_text "+ Tambah Akun" || adb shell input tap 900 175
sleep 4
shot screenshot-03-menu-tambah.png
tap_text "Tambah akun Muse" || adb shell input tap 400 1860
sleep 4
shot screenshot-03b-formulir-tambah-akun.png
adb shell input keyevent 4; sleep 2
adb shell input keyevent 4; sleep 2
ensure_foreground
# Halaman Saya
tap_text "Saya" || adb shell input tap 900 2220
sleep 4
shot screenshot-05-saya.png
# Pengaturan > Tampilan (latar foto)
tap_text "Pengaturan" || adb shell input tap 540 1270
sleep 4
shot screenshot-06-pengaturan.png
tap_text "Tampilan" || true
sleep 4
shot screenshot-07-pengaturan-tampilan-latar.png
adb shell dumpsys window windows | grep -i mCurrentFocus || true
ls -lh screenshot-*.png || true
