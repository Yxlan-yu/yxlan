#!/system/bin/sh
# Yxlan整合模块 启动脚本：按 /data/adb/yxlan/modules.conf 拉起已开启的子模块
MODDIR=${0%/*}
CTL="$MODDIR/yxlan-ctl"

if [ -x "$CTL" ]; then
  "$CTL" sync >/dev/null 2>&1
  exit 0
fi

# 回退：控制工具缺失时按旧逻辑全部启动
mkdir -p /data/adb/adbport /data/adb/turbo-charge 2>/dev/null
nohup sh "$MODDIR/adbport/service.sh" >/dev/null 2>&1 &
nohup sh "$MODDIR/charge/service.sh" >/dev/null 2>&1 &
sh "$MODDIR/shizuku/service.sh" >/dev/null 2>&1 </dev/null &
nohup sh "$MODDIR/display_fix/service.sh" >/dev/null 2>&1 &
nohup sh "$MODDIR/mem/service.sh" >/dev/null 2>&1 &
nohup sh "$MODDIR/uperf/service.sh" >/dev/null 2>&1 &
exit 0
