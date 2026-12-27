#!/system/bin/sh
# 充电加速模块启动脚本（Rust 单二进制：充电控制 + WebUI HTTP 服务 + 续航采样）
MODDIR=${0%/*}
# 已有守护在跑时直接退出，避免重复写 sysfs、争抢 8080 以及清空运行日志
[ -n "$(pidof turbo-charge)" ] && exit 0
DATA=/data/adb/turbo-charge
[ -d "$DATA" ] || mkdir -p "$DATA"
[[ -f "$DATA/log.txt" ]] && mv -f "$DATA/log.txt" "$DATA/log.txt.old"
echo "等待手机启动完毕，以确保时间准确。若只看到这一行内容，请立即联系模块作者！" > "$DATA/log.txt"
until [[ "$(getprop service.bootanim.exit)" == "1" ]]; do
    sleep 1
done
echo "手机启动完毕" >> "$DATA/log.txt"
echo "" >> "$DATA/log.txt"
ROOT=${MODDIR%/*}
nohup "$MODDIR/turbo-charge" "$ROOT" 8080 > /dev/null 2>&1 &
exit 0
