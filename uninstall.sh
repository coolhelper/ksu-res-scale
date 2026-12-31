#!/system/bin/sh
# 卸载模块时还原，避免残留覆盖值
export PATH=/system/bin:/system/xbin:/bin:/sbin:$PATH
/system/bin/wm size reset
/system/bin/wm density reset
echo "$(date '+%F %T') [ksu_res_scale] 模块已卸载，分辨率与密度已还原" > /data/local/tmp/ksu_res_scale_uninstall.log
rm -f /data/adb/ksu_res_scale.conf /data/local/tmp/ksu_res_scale.log
