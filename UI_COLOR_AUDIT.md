# UI 配色/布局二改准备：全库硬编码色值审计

> **状态（2026-12-08）：已完成设计定稿与代码实施。** 本文档保留为改色底账与新旧映射记录。
> 定稿体系：亮色「石板靛蓝」+ 暗色「曜石靛蓝」（同一靛蓝族的两次映射，调研依据：Refactoring UI / Stripe #635BFF / Linear #5E6AD2 的克制用色方法）。

## 定稿令牌终表（新旧映射）

| 令牌 | 旧值 | 亮色新值 | 暗色新值 |
|---|---|---|---|
| 画布 | `#EFEFF2` / `#18191E` | `#F8FAFC` | `#0B0D12` |
| 卡片/表面 | `#FFFFFF` / `#24252B` | `#FFFFFF` | `#10131A` / `#151924` |
| 描边 | `#CCCCCC`/`#BBBBBB` / `#555555`/`#E5E5E5` | `#E2E8F0`（强 `#CBD5E1`） | `#232836`（强 `#2E333D`） |
| 主文字 | `Colors.black87` / `Colors.white` | `#0F172A` | `#F2F3F5` |
| 次文字 | 灰系 | `#475569` | `#8A8F9C` |
| 弱文字 | `#AAAAAA` 等 | `#94A3B8` | `#565C68` |
| 强调色 | `#0071FF` / `#2C8CFF` / `Colors.blue` | `#4F46E5` | `#6366F1` |
| 强调软底 | — | `#EEF2FF` / 文字 `#3730A3` / 边 `#C7D2FE` | `#1B1F3A` / 文字 `#A5A8F5` |
| 在线/成功 | `#0A9471`/`#D0F7ED`/`#007F00`/`#21790B` | `#059669` / 底 `#ECFDF5` | `#34D399` / 底 `#0E2A22` |
| 危险 | `#E04F5F` / `Colors.redAccent` | `#DC2626` / 底 `#FEF2F2` | 同 |
| 工具栏未激活胶囊 | `Colors.grey[800]` | `#475569`（hover `#64748B`，双主题通用） | 同 |
| 标题栏 | 蓝渐变 `#0583EA`→`#0697EA` | 白 + 0.5px 底边框 | `#10131A` + 0.5px 底边框 |

## 实施记录（2026-12-08）

- 基座：`common.dart`（MyTheme 新增 8 令牌 + ColorThemeExtension + lightTheme/darkTheme + msgbox 色）、`tabbar_widget.dart`（TabbarTheme 亮暗）、`titlebar_widget.dart`（去渐变改主题感知）
- PC 主页：ID/密码板卡片化、ID 输入框卡片化（修复 background 边框隐形隐患）、密码规则 chips 收口
- PC 设置：关于横幅 → 软靛蓝卡；server_page 渐变 → 纯 accent（桌面）/ `#DC2626`（手机警告）；port_forward 监听横幅/斑马行；dialog chips；remote_toolbar 未激活胶囊石板化 + 红色精化
- APK：主页群入口软卡（Q 头像+chevron）、ID 卡描边、更新横幅 `#DC2626`；设置页顶部新增 QQ 群支持卡（新增 cn.rs 翻译 2 条）
- 决策记录：会话工具栏「更多」重组暂缓——现有按钮即折叠菜单，重排收益低/回归风险高，仅做视觉升级


---

## 1. 主题体系结构（改色的中心入口）

| 层 | 位置 | 作用 |
|---|---|---|
| `MyTheme` 静态常量 | `flutter/lib/common.dart:248` | 全局品牌色常量（accent、grayBg、idColor 等） |
| `ColorThemeExtension` | `flutter/lib/common.dart:169`（light）/`:183`（dark） | 扩展色：border/highlight/toast/divider 等，亮暗两套 |
| `TabbarTheme` | `common.dart`（ThemeExtension，供 tabbar_widget 使用） | 标签页配色，亮暗两套 |
| `lightTheme` / `darkTheme` | `flutter/lib/common.dart:372` / `:471` | ThemeData 总装配入口（含 colorScheme、组件主题） |
| 页面散落硬编码 | 见 §3 | **绕过主题**，改色时需逐处收口 |

**重要特性**：`useMaterial3: false`（Material 2 体系）。改主题时不能照搬 M3 的 colorScheme seed 逻辑，主题行为按 M2 处理。

---

## 2. 全库量化统计

| 写法 | 出现次数 | 说明 |
|---|---|---|
| `Color(0xAARRGGBB)` | 53 处 / **41 个唯一值** | 其中 common.dart 占 32 处（主题定义区，应改），页面/组件散落约 21 处 |
| `Color.fromARGB(...)` | 35 处 | 主要在 tabbar_widget(11)、desktop_home_page(4)、dialog(3)、common(4) 等 |
| `Colors.red` | 54 处 | 多为语义错误/删除色（dialog 7、ab_model 13 等） |
| `Colors.blue` | 15 处 | 注意：`colorScheme.primary = Colors.blue`（common.dart:455），与 accent #0071FF 不一致 |
| `Colors.green` | 10 处 | 在线状态色（含 ColorThemeExtension 的 `me`） |
| `Colors.grey[x]` | 13 处 | 拖动指示器、滚动条、图标辅助色 |
| `Colors.orange` | 9 处 | 警示/状态点缀 |

---

## 3. 页面/组件层散落硬编码清单（逐处定位，共约 21 处）

### 品牌蓝系（改主色调时必须一起动）

| 位置 | 色值 | 语义 |
|---|---|---|
| `desktop/widgets/titlebar_widget.dart:3` | `#0C6AF6` | sidebarColor（标题栏侧边） |
| `desktop/widgets/titlebar_widget.dart:4-5` | `#0583EA` → `#0697EA` | 无边框窗口标题栏**渐变背景**（渐变两端） |
| `desktop/pages/desktop_home_page.dart:35` | `#2F65BA` | borderColor（主页卡片描边） |
| `desktop/pages/desktop_setting_page.dart:2689` | `#2C8CFF`（小写 2c8cff） | 「关于」页信息横幅底色（与 MyTheme.button #2C8CFF 同值异写） |
| `desktop/pages/server_page.dart:465-466` | `#00BFE1`、`#0071FF` | 蓝青组合（疑似 ID/信息展示强调色对） |
| `mobile/pages/server_page.dart:320-321` | `#E242BC`、`#F4727C` | 粉红组合（同上，移动端对应元素） |

### 状态绿系（在线/成功状态）

| 位置 | 色值 | 语义 |
|---|---|---|
| `common/widgets/dialog.dart:166,170` | `#0A9471` / `#D0F7ED` | 成功状态文字/底色对 |
| `desktop/pages/desktop_home_page.dart:1069,1073` | `#0A9471` / `#D0F7ED` | 同上（连接状态卡片） |
| `desktop/pages/port_forward_page.dart:138` | `#007F00` | "就绪"状态文字绿色 |

### 中性/暗色系

| 位置 | 色值 | 语义 |
|---|---|---|
| `desktop/pages/desktop_home_page.dart:354,369` | `#DDDDDD` | 亮色模式下的浅灰（点状元素/分隔） |
| `desktop/pages/port_forward_page.dart:149` | `#DDDDDD` | 小字号辅助文字 |
| `desktop/pages/port_forward_page.dart:265-266` | `#202020` / `#F4F5F6` | 暗色态/亮色态局部背景切换 |
| `common/widgets/dialog.dart` 等 | `#121212` 等 | 暗色变体 |
| `mobile/pages/remote_page.dart:1212` | `#AA000000` | 半透明黑色遮罩 |
| `desktop/widgets/tabbar_widget.dart:90` | `#00000000`（0x00000000） | 全透明背景 |

### 主题定义区专属（在 common.dart 内，属于「应改」而非「收口」）

`#24252B`（暗色边框/卡片底）、`#18191E`（暗色 scaffold/dialog 底）、`#212121`（canvasColor）、`#3F3F3F`（暗色 highlight）、`#470F2D`（暗色错误横幅底）、`#FDEEEB`（亮色错误横幅底）、`#E5E5E5`（亮色 highlight）、`#CCCCCC`/`#BBBBBB`（亮色边框）、`#555555`（暗色边框）、`#ECECEC`（亮色弹窗描边）、`#AAAAAA`（hint 色）、`#EFEFF2`（grayBg）、`#00B6F0`（idColor）、`#0071FF`/`#AA0071FF`/`#770071FF`（accent 及两个透明度变体）、`#21790B`（cmIdColor）、`#E04F5F`、`#AD448E`、`#32BEA6` 等。

---

## 4. 改配色时的行动清单（建议顺序）

1. **中心收口**：`MyTheme` 常量 + `ColorThemeExtension.light/dark` + `TabbarTheme` + `lightTheme/darkTheme`（common.dart:372/471）——改这一层即可覆盖约 85% 的 UI。
2. **对位替换散落区**：按 §3 清单逐处替换，注意：
   - 标题栏渐变是**双色渐变**，换主色需同时改 `backgroundStartColor`/`backgroundEndColor` 两端；
   - `#2C8CFF` 与 `MyTheme.button` 同值，应统一改为引用常量而非再写一遍 hex；
   - `server_page.dart` 的蓝青/粉红**色对**是成对使用的强调色，需成对替换。
3. **语义色不动或轻动**：`Colors.red`（错误/删除）、`Colors.green`（在线）是全局语义色，建议改用 `colorScheme.error` / 统一状态色常量，但不建议换语义本身。
4. **顺手修复**：`colorScheme.primary = Colors.blue`（common.dart:455）与品牌 accent #0071FF 不一致，收口时统一。

## 5. 风险提示

- `useMaterial3: false`：M2 的 colorScheme 字段行为与 M3 不同，改 `primary/secondary` 前先确认实际影响的组件范围。
- 部分色值带透明度（0xAA/0x77 前缀），替换时需保持 alpha 通道一致。
- 布局尺寸常量（圆角 5-18px、对话框 padding 24）集中在 MyTheme 类内，与色值同文件管理，改布局时同一入口。
- 所有改动的视觉验证依赖 CI 产物（exe/APK），每轮验证约 30-60 分钟；建议批量改完一次触发。
