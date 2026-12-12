# 潮生 · Tidebloom

一款离线单人卡牌游戏，使用 Godot 4.7.1 与 GDScript 开发。每手从六张牌里选三张。最后打出的那张会变成下一手的起点。

![晨海牌桌](docs/table.png)

## 第一手

点 **启航**，依次选 **3、4、5**，点 **出牌**。这手有 12 点基础分、8 点连线分、4 点双连奖励和 6 点顺子奖励，共 30 分。留下的 5 可以接同色牌，也能接任意 4 或 6。每岛只有四手，换牌不耗手数。

- 同花色或相差 1 就能连线，每条 +4。三张牌内部两条都连上，额外 +4。同色、顺子各 +6，可叠加。三张同点 +12。
- 金星标出可连的下一张，点已选的牌可撤回。选满三张后点分数看明细。右下角星光每岛提供一次最高分建议，未来手牌不参与计算。
- 第一次出海从白帆开始。过岛后从信物中选一件，结合海况搭配本局加成。走完八岛可返港或继续远洋。
- 过岛、新印记、每周委托增加航历，逐步解锁四艘船。下次新航行可选择船和三档难度。航海录记录 12 枚印记、16 件信物和本机成绩。
- 每日潮汐按本地日期使用固定种子、白帆和逐浪难度。周一轮换三份委托。普通与每日航行独立保存。返港箭头保留进度，结束航行会放弃当前局。
- 触屏与鼠标直接点按。键盘用 1–6 选牌，Enter 出牌，R 换牌，H 提示，Esc 返回。偏好中可关音效和动态效果。

## 开发与构建

使用 Godot 4.7.1 标准版，Compatibility 渲染器，无插件。在项目管理器中导入 project.godot，按 F5 运行。也可在项目根运行下列 PowerShell 命令。其他平台可将 godot_console 换成对应的编辑器命令。

```powershell
godot_console --headless --import
godot_console --headless --script tests/rules.gd
godot_console --headless --script tests/flows.gd
godot_console --headless --script tests/simulate.gd -- 300
godot_console
```

安装同版本导出模板。Android 需在编辑器配置 JDK 17 和 SDK，参见 [Android 导出说明](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html)。

```powershell
New-Item -ItemType Directory -Force -Path build/windows,build/android
godot_console --headless --export-release Windows build/windows/Tidebloom.exe
godot_console --headless --export-debug Android build/android/Tidebloom.apk
```

Windows 运行时将 EXE 和 PCK 留在同一目录。Android 为调试包，适合本地测试。未配置商店签名。当前未发布 iOS。开发机可用 `godot_console --script tests/capture.gd -- <已存在的输出目录>` 生成界面截图，需可用的图形环境。

## 架构

|目录|职责|
|---|---|
|core/almanac.gd|岛屿、船、信物、印记与海况表|
|core/voyage.gd|纯规则、分数预览、确定性发牌、奖励、成长|
|core/journal.gd|本地双份轮换存档与 SHA-256 校验|
|ui|布局绘制、弹窗、触控与键盘输入|
|audio|实时生成的五声音阶提示音|
|tests|规则回归、流程回归、策略模拟、分辨率检查|

[测试与局限](docs/validation.md) · [插画生成说明](docs/art.md) · [第三方资源](NOTICE.md) · [MIT 许可](LICENSE)
