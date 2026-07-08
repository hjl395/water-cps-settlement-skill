param(
  [string]$SkillsRoot
)

$ErrorActionPreference = "Stop"

if ([string]::IsNullOrWhiteSpace($SkillsRoot)) {
  if (-not [string]::IsNullOrWhiteSpace($env:CODEX_HOME)) {
    $SkillsRoot = Join-Path $env:CODEX_HOME "skills"
  } else {
    $SkillsRoot = Join-Path $HOME ".codex\skills"
  }
}

$skillDir = Join-Path $SkillsRoot "water-cps-settlement"
$agentsDir = Join-Path $skillDir "agents"

New-Item -ItemType Directory -Force -Path $agentsDir | Out-Null

$skillMd = @'
---
name: water-cps-settlement
description: Merge monthly water/hydropower channel CPS settlement tables into one Excel workbook. Use when the user provides screenshots, copied table text, CSV/XLSX data, or corrections for AI提效营/数据分析/水利水电渠道结算, including 5月/6月 or other month settlement summaries, CPS成交单数, CPS成单金额, CPS退款, 应扣除退款, 成本增加项, 印刷成本, and asks to 合并成一个表/更新以前的表/生成结算汇总.
---

# 水利水电渠道 CPS 结算合并

## Workflow

1. Extract each source table into one normalized row per `项目 + 月份`.
2. If the user references an earlier workbook, update that workbook; otherwise create a new `.xlsx`.
3. Prefer using the `spreadsheets` skill or the available spreadsheet authoring tool to create/update Excel. Keep formulas live and numbers typed.
4. Verify the table values, formula errors, and a rendered preview before final delivery.
5. Final response should summarize the changed totals briefly and link only the final `.xlsx`.

## Standard Columns

Use these columns in this order unless the user asks otherwise:

`项目`, `月份`, `例子数`, `CPS成交单数`, `CPS成单金额`, `CPS结算比例`, `CPS转化率`, `CPS退款`, `CPS应结算金额`, `应扣除退款`, `实际结算金额`, `增加项明细`, `应增加成本`, `含增加项结算金额`, `备注`

If an existing workbook already uses similar names, preserve the style and either keep its existing column labels or rename minimally for clarity.

## Field Rules

- `项目`: Normalize visible project names such as `AI提效营` and `数据分析`. Preserve other project names as provided.
- `月份`: Use visible month labels like `5月`, `6月`.
- `例子数`, `CPS成交单数`: Store as numbers.
- `CPS成单金额`, `CPS退款`, `应扣除退款`, `应增加成本`: Store as numbers.
- `CPS结算比例`: Default to `30%` when screenshots imply `CPS应结算金额 = CPS成单金额 x 30%`. If the source shows a different explicit ratio, use the source value and note it.
- `CPS转化率`: Formula `=IFERROR(CPS成交单数/例子数,0)`.
- `CPS应结算金额`: Formula `=ROUND(CPS成单金额*CPS结算比例,3)` unless the source provides a conflicting explicit value; then use the source value and explain in `备注`.
- `实际结算金额`: Formula `=ROUND(CPS应结算金额-应扣除退款,3)`.
- `含增加项结算金额`: Formula `=ROUND(实际结算金额+应增加成本,3)`.

Important distinction:

- Refunds and `应扣除退款` reduce settlement.
- Card printing costs, book card costs,补差, or any user-described `增加`, `加上`, `补`, `应增加成本` increase settlement.
- If the user corrects "不是扣除，是增加", change the affected formula from subtraction to addition without asking again.

## Handling Input

Accept any of these source forms:

- Screenshots of Excel-like settlement sheets.
- Pasted two-column summaries where the left column is 项目/指标 and the right column is 内容/数值.
- Existing `.xlsx` workbooks.
- Free-form corrections such as `AI提效营，卡片印数，两本书的卡片印刷成本：抓瞎养马 300，openclaw一人公司 300`.

For free-form cost/addition lines:

1. Attach the adjustment to the project/month stated by the user.
2. Put itemized text in `增加项明细`, joined with `；`.
3. Sum item amounts into `应增加成本`.
4. Add it into `含增加项结算金额`.

Ask a short clarification only when the project/month or amount cannot be inferred safely. Otherwise proceed with the most likely interpretation and note assumptions in `备注`.

## Output Formatting

- Use one sheet named `结算汇总`.
- Add a clear title row and a short source/assumption note row.
- Use an Excel table with filters and a total row.
- Freeze the header row.
- Hide gridlines when explicit borders/fills are used.
- Use readable number formats:
  - Counts: `#,##0`
  - Amounts: `#,##0.000` for settlement values when decimals like `837.132` appear.
  - CPS成单金额: `#,##0.00`
  - Rates: `0.00%`
- Keep the summary visually simple: blue header, light yellow detail rows, light green total row are acceptable defaults.

## Verification Checklist

Before final response:

- Confirm one row exists for each source project-month.
- Confirm total `例子数`, `CPS成交单数`, `CPS成单金额`, `实际结算金额`, `应增加成本`, and `含增加项结算金额`.
- Scan formulas for `#REF!`, `#DIV/0!`, `#VALUE!`, `#NAME?`, and `#N/A`.
- Render a preview and fix clipped headers or unreadable values.
'@

$openaiYaml = @'
interface:
  display_name: "水利水电结算合并"
  short_description: "合并水利水电渠道CPS月度结算表并处理退款和增加项"
  default_prompt: "Use $water-cps-settlement to merge two monthly CPS settlement tables into one Excel workbook."
'@

Set-Content -LiteralPath (Join-Path $skillDir "SKILL.md") -Value $skillMd -Encoding UTF8
Set-Content -LiteralPath (Join-Path $agentsDir "openai.yaml") -Value $openaiYaml -Encoding UTF8

Write-Host "Installed water-cps-settlement skill to: $skillDir"
Write-Host "Restart Codex or start a new thread, then invoke with: `$water-cps-settlement"
