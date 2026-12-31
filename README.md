# ksu-res-scale

按百分比等比缩放逻辑分辨率的 KernelSU 模块，主要用来给游戏省点 GPU 负载。

在自己那台 Redmi K Pad 2（3008×1880 / HyperOS 3 / Android 16）上用，脚本没写死机型和方向：每次从 `wm size` 读 Physical size，按输出的宽高顺序算，横竖屏平板都能跑。

## 干了什么

- `wm size WxH` 改的是系统报告给应用的逻辑分辨率，渲染缓冲区跟着变小
- 同步等比缩放 `wm density`，dp 布局和 UI 物理大小保持不变
- 面板还是原生分辨率，画面由合成器放大输出，文字锐度会略降
- `wm` 的覆盖值重启就没了，所以开机完成后由模块重设，另外做了一次被 ROM 写回的校验重试

默认 80%：3008×1880 → 2406×1504，渲染像素从 565 万降到 362 万。

## 安装

KSU 管理器 → 模块 → 从本地安装 → 选 zip。装完立即生效一次，之后每次开机自动重设。

也可以手动把文件放到 `/data/adb/modules/ksu_res_scale/`，`*.sh` 给 755，重启。

不需要 Zygisk，也不注入任何进程。

## 配置

配置文件 `/data/adb/ksu_res_scale.conf`（刷入时生成）：

```
SCALE_PCT=80
SCALE_DENSITY=1
MIN_DENSITY=160
BOOT_DELAY=3
```

改完执行：

```
su -c 'sh /data/adb/modules/ksu_res_scale/apply.sh'
```

立即生效，不用重启。常用档位（基于 3008×1880）：

| SCALE_PCT | 大约分辨率 | 渲染像素 |
|---|---|---|
| 90 | 2706×1692 | 81% |
| 80（默认） | 2406×1504 | 64% |
| 75 | 2256×1410 | 56% |
| 67 | 2012×1258 | 45% |

`SCALE_PCT=100` 等于还原。

## 还原

```
su -c 'wm size reset; wm density reset'
```

或者把 `SCALE_PCT` 改成 100 再 apply 一次。卸载模块也会自动 reset 并删掉配置文件。

## 已知问题

- HyperOS 自带的"分辨率 / 显示大小"设置会和它互相覆盖，先在系统设置里固定住。开机后被写回就把 `BOOT_DELAY` 调大（上限 30 秒）。
- 改完个别应用界面错位，强停重开就好，有些应用不监听 Configuration 变更。
- 收益主要在游戏、视频这类重度 GPU 场景，日常桌面滑动感知不明显。面板物理分辨率没变，文字会稍微糊一点。

日志：`/data/local/tmp/ksu_res_scale.log`

## 编译

没有编译步骤，纯 shell，改完文件重新 zip 就能刷。

## License

MIT
