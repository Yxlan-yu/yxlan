#!/system/bin/sh
# 内存释放 + 手机分身系统切换守护（独立组件，不依赖 Uperf 引擎）
BASEDIR="$(dirname $(readlink -f "$0"))"
[ -n "$(pidof uperf-mem)" ] && exit 0
if [ -x "$BASEDIR/uperf-mem" ]; then
    nohup "$BASEDIR/uperf-mem" >/dev/null 2>&1 &
fi
exit 0
