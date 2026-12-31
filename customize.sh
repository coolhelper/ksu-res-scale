# KernelSU customize.sh —— 由安装器 source 执行
# 可用变量：MODPATH（模块安装目录）、KSU

CONF=/data/adb/ksu_res_scale.conf

if [ ! -f "$CONF" ]; then
  cat > "$CONF" <<'EOF'
# ===== 分辨率等比缩放配置 =====
# 缩放百分比（基于物理分辨率的线性尺寸），范围 40~100
# 80 = 80% 线性尺寸 -> 64% 渲染像素；100 = 还原
SCALE_PCT=80
# 是否同步等比缩放 density（保持 UI 物理大小与布局不变）：1=是 0=否
SCALE_DENSITY=1
# density 下限保护，避免过小导致界面异常
MIN_DENSITY=160
# 开机完成后额外等待秒数，避开厂商显示设置写入
BOOT_DELAY=3
EOF
  chmod 644 "$CONF"
  ui_print " 已生成默认配置: $CONF"
else
  ui_print " 保留已有配置: $CONF"
fi

# 确保启动脚本具备可执行权限（KSU 只执行 chmod +x 过的脚本）
for f in boot-completed.sh hotrun.sh apply.sh uninstall.sh; do
  [ -f "$MODPATH/$f" ] && chmod 755 "$MODPATH/$f"
done

# 安装后立即跑一次，无需重启即可生效
export MODULE_HOT_RUN_SCRIPT=hotrun.sh

ui_print " 分辨率等比缩放模块已安装"
ui_print " 改比例：编辑 /data/adb/ksu_res_scale.conf 后执行"
ui_print " su -c 'sh /data/adb/modules/ksu_res_scale/apply.sh'"
