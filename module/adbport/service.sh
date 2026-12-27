#!/system/bin/sh
# KernelSU 启动钩子：实际逻辑由 Rust 守护 adbportd 承担
MODDIR=${0%/*}
BIN="$MODDIR/adbportd"
CFG=/data/adb/adbport
mkdir -p "$CFG" 2>/dev/null
[ -f "$CFG/port.txt" ] || printf '5555\n' >"$CFG/port.txt" 2>/dev/null
[ -f "$CFG/enabled.txt" ] || printf '1\n' >"$CFG/enabled.txt" 2>/dev/null

# 单实例互斥：避免重复触发 boot 造成多次 adbd 重启与双监控进程
LOCK="$CFG/boot.lock"
mkdir "$LOCK" 2>/dev/null || exit 0
echo "$$" > "$LOCK/pid" 2>/dev/null

i=0
while [ "$(getprop sys.boot_completed)" != "1" ] && [ "$i" -lt 180 ]; do
  sleep 1
  i=$((i + 1))
done
sleep 5

"$BIN" boot >/dev/null 2>&1
rm -rf "$LOCK" 2>/dev/null
exit 0
