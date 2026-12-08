---
name: 实验与分析任务单
about: 由总负责人（Claude）派发给执行者（Codex）的标准化实验/脚本工单，7 项要素缺一不可
title: "[Task] <简明扼要的任务标题>"
labels: ["experiment"]
---

## 1. 背景与目标
一句话说明本任务在整体论文证据链中的位置，以及要验证的具体问题。

## 2. 输入（Inputs）
- 代码 / 配置基线：`<路径或 commit>`
- 数据集 / 权重依赖：`<路径与校验要求>`
- 关联预注册条款：`workspace/reports/preregistration.md` 第 `<X>` 节

## 3. 执行步骤（Steps）
1. `<步骤 1>`
2. `<步骤 2>`
3. `<步骤 3>`

## 4. 预期产出路径（Outputs）
- 脚本：`workspace/scripts/<script_name>.py`
- 运行元数据与日志：`workspace/runs/<exp_name>/{resolved_config.yaml, run.meta.json, stdout.log}`
- 结果摘要 / 报告：`workspace/reports/<report_name>.md`（或 `.json` / `.csv`）

## 5. 完成判据（Acceptance Criteria）
- [ ] 判据 1（须有可核验的文件、命令输出或数值指标）
- [ ] 判据 2
- [ ] 判据 3（脚本不含硬编码路径，可由单条命令复现）

## 6. 事前判读规则（Pre-specified Interpretation Rules）
> **必须在看到实验结果前写定，严禁事后按结果改口：**
- 若指标满足 `<条件 A>`，则判读为 `<结论 A>`；
- 若置信区间跨 0 或 `p >= 0.05`，如实报告为「不显著 / 区间包含 0」，后续采取 `<预案 B>`；
- 若出现 `<异常情形 C>`，立即触发熔断并在本 Issue 下停机汇报。

## 7. 前置依赖与截止节点
- 前置依赖 Issue：`#<依赖号>`（若无填「无」）
- 计划完成节点：`<YYYY-MM-DD 或里程碑阶段>`
