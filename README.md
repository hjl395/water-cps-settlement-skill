# water-cps-settlement

水利水电渠道 CPS 月度结算合并 Codex Skill。

## 一键安装

在 Windows PowerShell 中运行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -Command "irm 'https://raw.githubusercontent.com/hjl395/water-cps-settlement-skill/main/install-water-cps-settlement-skill.ps1' | iex"
```

安装后新开 Codex 对话，使用：

```text
$water-cps-settlement
```

## 能处理什么

- 合并 AI提效营、数据分析等水利水电渠道 CPS 月度结算表。
- 支持截图、复制出来的表格文本、CSV/XLSX 数据。
- 自动统一字段、计算 CPS 转化率、应结算金额、退款扣减、增加项。
- 退款/应扣除退款会扣减结算；卡片印刷成本、补差等增加项会加到结算里。

## 仓库内容

- `install-water-cps-settlement-skill.ps1`: 自包含安装脚本。
- `skill/water-cps-settlement/`: Skill 源文件。
