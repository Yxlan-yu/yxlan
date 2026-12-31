#!/system/bin/sh
# 只清理运行期入口/锁与充电 sysfs，保留配置数据
rm -f /data/adb/ksu/bin/adbport 2>/dev/null
if [ -f /data/adb/adbport/mon.pid ]; then
  mp=$(cat /data/adb/adbport/mon.pid 2>/dev/null | tr -d ' \r\n')
  case "$mp" in ''|*[!0-9]*) ;; *) kill "$mp" 2>/dev/null ;; esac
  rm -f /data/adb/adbport/mon.pid 2>/dev/null
fi
# 停掉全部 Rust 守护
for p in turbo-charge adbportd display_fixd shizukud uperf-mem uperf; do
  killall "$p" 2>/dev/null
done
g=$(cat /data/adb/shizuku_keep.lock/pid 2>/dev/null)
[ -n "$g" ] && grep -qa 'shizukud\|shizuku.*service\.sh' "/proc/$g/cmdline" 2>/dev/null && kill -9 "$g" 2>/dev/null
rm -rf /data/adb/shizuku_keep.lock 2>/dev/null
rm -f /data/local/tmp/display_fix.pid /data/local/tmp/uperf_logcat.log /data/adb/adbport/boot.lock 2>/dev/null
rm -rf /data/local/tmp/uperf_crash_recuser.lock 2>/dev/null
rm -f /data/adb/adbport/log.pause /data/adb/turbo-charge/log.pause \
      /data/adb/modules/yxlan/shizuku/log.pause \
      /data/local/tmp/display_fix.log.pause /data/local/tmp/uperf_mem.log.pause 2>/dev/null
# 还原固定端口持久化属性（不重启 adbd，避免打断当前无线连接）
resetprop persist.adb.tcp.port "" 2>/dev/null
# 充电 sysfs 兜底还原（防止守护被强杀后停在停充/限流状态）
echo 1 > /sys/class/power_supply/battery/charging_enabled 2>/dev/null
echo 1 > /sys/class/power_supply/battery/battery_charging_enabled 2>/dev/null
echo 0 > /sys/class/power_supply/usb/input_suspend 2>/dev/null
echo 0 > /sys/class/power_supply/battery/input_suspend 2>/dev/null
echo 0 > /sys/class/power_supply/usb/thermal_remove 2>/dev/null
echo 1 > /sys/class/power_supply/battery/step_charging_enabled 2>/dev/null
rm -f /data/adb/yxlan/modules.conf 2>/dev/null
exit 0
