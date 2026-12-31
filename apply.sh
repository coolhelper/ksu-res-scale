#!/system/bin/sh
# 核心逻辑：读取物理分辨率/密度 -> 按百分比等比缩放 -> wm 覆盖
# 可被 boot-completed.sh、hotrun.sh 或手动调用：sh apply.sh
MODDIR=${0%/*}

CONF=/data/adb/ksu_res_scale.conf
LOG=/data/local/tmp/ksu_res_scale.log
export PATH=/system/bin:/system/xbin:/bin:/sbin:$PATH
WM=/system/bin/wm

log() {
  echo "$(date '+%F %T') [ksu_res_scale] $*" >> "$LOG"
}

# ---- 载入配置 ----
[ -f "$CONF" ] || CONF="$MODDIR/scale.conf"
SCALE_PCT=80
SCALE_DENSITY=1
MIN_DENSITY=160
BOOT_DELAY=3
[ -f "$CONF" ] && . "$CONF"

case "$SCALE_PCT" in ''|*[!0-9]*) SCALE_PCT=80 ;; esac
[ "$SCALE_PCT" -ge 40 ] 2>/dev/null || SCALE_PCT=80
[ "$SCALE_PCT" -le 100 ] 2>/dev/null || SCALE_PCT=100
case "$MIN_DENSITY" in ''|*[!0-9]*) MIN_DENSITY=160 ;; esac
case "$BOOT_DELAY" in ''|*[!0-9]*) BOOT_DELAY=3 ;; esac
[ "$BOOT_DELAY" -le 30 ] 2>/dev/null || BOOT_DELAY=30

# ---- 等系统起来，wm 才能用 ----
i=0
while [ "$(getprop sys.boot_completed)" != "1" ] && [ "$i" -lt 60 ]; do
  sleep 1
  i=$((i+1))
done
sleep "$BOOT_DELAY"

# ---- 读取物理值（不硬编码机型/方向，直接沿用 wm 输出的宽高顺序）----
raw_size=$($WM size 2>/dev/null | awk '/Physical size/{print $3}')
raw_density=$($WM density 2>/dev/null | awk '/Physical density/{print $3}')
pw=${raw_size%%x*}
ph=${raw_size##*x}
case "$pw$ph" in
  ''|*[!0-9]*) log "无法解析 Physical size: '$raw_size'，放弃本次设置"; exit 1 ;;
esac

# ---- 100% = 还原 ----
if [ "$SCALE_PCT" -eq 100 ]; then
  $WM size reset
  $WM density reset
  log "SCALE_PCT=100 -> 已还原物理分辨率与密度 ($raw_size / $raw_density)"
  exit 0
fi

# 先按高度缩放，再按原始宽高比反推宽度，保证严格 16:10；两边取偶数
nh=$(( $ph * $SCALE_PCT / 100 / 2 * 2 ))
nw=$(( $nh * $pw / $ph / 2 * 2 ))
[ "$nw" -gt 0 ] && [ "$nh" -gt 0 ] || { log "计算结果异常: ${nw}x${nh}"; exit 1; }

if [ "$SCALE_DENSITY" = "1" ] && [ -n "$raw_density" ]; then
  nd=$(( $raw_density * $SCALE_PCT / 100 ))
  [ "$nd" -lt "$MIN_DENSITY" ] && nd=$MIN_DENSITY
else
  nd=
fi

$WM size "${nw}x${nh}"
if [ -n "$nd" ]; then
  $WM density "$nd"
else
  $WM density reset
fi

# ---- 厂商 ROM 可能在开机阶段写回自己的显示设置，校验并补一次 ----
sleep 2
cur=$($WM size 2>/dev/null | awk '/Override size/{print $3}')
if [ "$cur" != "${nw}x${nh}" ]; then
  log "检测到被覆盖 (当前=$cur)，重试一次"
  $WM size "${nw}x${nh}"
  [ -n "$nd" ] && $WM density "$nd"
  cur=$($WM size 2>/dev/null | awk '/Override size/{print $3}')
fi

log "物理=${pw}x${ph}/${raw_density}dpi 比例=${SCALE_PCT}% 目标=${nw}x${nh}/${nd:-原值}dpi 实际=${cur:-无override} 渲染像素=$(( $nw * $nh )) (原 $(( $pw * $ph )))"
