#!/system/bin/sh
# 开机完成后尽早拉起 Shizuku（其余服务由 service.sh 负责）
MODDIR=${0%/*}
grep -q '^shizuku=0$' /data/adb/yxlan/modules.conf 2>/dev/null && exit 0
[ -f "$MODDIR/shizuku/boot-completed.sh" ] && sh "$MODDIR/shizuku/boot-completed.sh" >/dev/null 2>&1 &
exit 0
