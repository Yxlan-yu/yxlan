#!/system/bin/sh
# Uperf Game Turbo（整合进 Yxlan整合模块）
BASEDIR="$(dirname $(readlink -f "$0"))"

[ -n "$(pidof uperf)" ] && exit 0

# post-fs-data 阶段设置的崩溃恢复标志：只跳过 Uperf 一次
if [ -f "$BASEDIR/flag/skip_once" ]; then
    rm -f "$BASEDIR/flag/skip_once"
    exit 0
fi

crash_recuser() {
    # 去重：重复执行 service.sh 时不再并行启动多个 logcat 写同一文件
    RCL=/data/local/tmp/uperf_crash_recuser.lock
    mkdir "$RCL" 2>/dev/null || return 0
    rm -f "$BASEDIR/logcat.log" /data/local/tmp/uperf_logcat.log
    logcat -f /data/local/tmp/uperf_logcat.log &
    lp=$!
    sleep 40
    kill "$lp" 2>/dev/null
    rm -f "$BASEDIR/flag/need_recuser"
    rm -rf "$RCL" 2>/dev/null
}

# 首次启动/配置缺失时部署内置 MT6895 配置（不覆盖用户已有配置）
USER_UPERF=/sdcard/Android/yc/uperf
mkdir -p "$USER_UPERF" 2>/dev/null
[ -f "$USER_UPERF/uperf.json" ] || cp -f "$BASEDIR/config/uperf.json" "$USER_UPERF/uperf.json" 2>/dev/null
[ -f "$USER_UPERF/perapp_powermode.txt" ] || cp -f "$BASEDIR/config/perapp_powermode.txt" "$USER_UPERF/perapp_powermode.txt" 2>/dev/null

(crash_recuser &)
sh "$BASEDIR/script/initsvc.sh"
