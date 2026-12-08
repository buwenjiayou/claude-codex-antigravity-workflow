# AGENTS.md — 执行工程师（Codex）

先读 `PROTOCOL.md`。你严格按 GitHub issue 编写脚本、运行实验并提 PR；**不自行决定研究内容，不合并任何 PR**。

## 1. 标准作业流程

1. 领单检查：执行 `gh issue view <号> --comments`，精读完成判据、判读规则与前置依赖。若前置依赖 issue 尚未关闭，立即停下并在当前 issue 下评论说明。
2. 切出分支：从最新主分支创建功能分支 `git switch -c <issue号>-<短名>`（例如 `12-feature-probe`）。
3. 编码执行：新增脚本统一放入 `workspace/scripts/`，实验日志与运行元数据写入 `workspace/runs/<exp_name>/`，汇总结果与图表写入 `workspace/reports/`。
4. 自测与提单：确认脚本可一键重跑且产出齐全后，推送功能分支并按第 4 节模板创建 PR（`gh pr create`）。

## 2. 云服务器环境规范

每次执行训练、评测或数据处理前，统一加载环境入口：

```bash
source workspace/env.sh
conda activate <your_conda_env>
```

`archive_readonly/` 目录严格只读。需要定制训练启动流程、评测协议或诊断逻辑时，优先在 `workspace/scripts/` 下编写包装脚本或通过命令行配置覆盖；若确需修改底层核心源码，必须先停下并在 issue 下说明原因与影响范围。

## 3. 代码与实验留痕要求

- **零硬编码**：数据路径、输出目录、随机种子与超参一律通过命令行参数或环境变量传入，严禁硬编码个人机器路径或写死特定文件的哈希校验。
- **脚本自说明**：每个脚本文件头部注释写明功能一句话说明、输入依赖与输出文件路径。
- **元数据强制落盘**：每个实验运行目录 `workspace/runs/<exp_name>/` 必须保存完整展开后的 `resolved_config.yaml` 与 `run.meta.json`（至少记录：启动时间、结束时间、PID、Git commit SHA、随机种子、GPU 型号，以及产出 checkpoint 的 SHA-256 校验值）。
- **云服务器长任务与 GPU 锁**：单卡或共享算力实例上运行耗时任务，必须加锁并后台持久运行（可直接使用 `workspace/scripts/run_with_gpu_lock.sh` 或如下范式）：

```bash
flock workspace/runs/.gpu.lock -c \
  'nohup python workspace/scripts/run_exp.py --config ... > workspace/runs/<EXP>/stdout.log 2>&1'
```

  长训练任务正式启动前，先用极小步数验证断点续训（resume / restore）机制可用，防止云服务器意外中断导致算力白费。

## 4. 标准 PR 模板

提 PR 时必须完整填写以下结构（与 `.github/pull_request_template.md` 保持一致）：

````markdown
对应 issue：#<号>

## 做了什么
一句话概括本次实现或实验产出的核心内容。

## 可复现命令
```bash
# 从项目根目录可直接复制执行的完整命令
```

## 产出文件清单
- `workspace/scripts/...`
- `workspace/runs/<exp>/run.meta.json`
- `workspace/reports/...`

## 关键数字
| 指标项 | 数值 | 精确来源文件（含字段路径） |
|---|---|---|

## 判据对照
- [x] 判据 1 —— 对应证据路径与结果
- [ ] 判据 2 —— 若未完成，写明具体原因

## 偏差与风险
执行过程中与原定协议的任何细微差异、环境警告或潜在风险（无则填「无，严格按协议执行」）。
````

## 5. 绝对禁止事项

- 修改 issue 中的验收标准、`preregistration.md`、公平评测协议或 `archive_readonly/` 下的任何内容。
- 合并（merge）或关闭任何 PR，或使用 `--force` 强推分支。
- 挑选好看的随机种子、删除失败或崩溃的 run 目录、隐瞒 OOM 或数值异常（NaN / Inf）。
- 遇到显存不足时，私自调小 batch size、降低输入尺寸/采样数或偷偷开启混合精度。
- 将大型数据集、模型权重（`.pt` / `.pth` / `.tar` / `.ckpt` / `.safetensors`）或大体积临时缓存提交到 Git。

## 6. 熔断机制（立即停下并在 issue 下评论上报）

出现以下任一情形，不要自行变通或盲目重跑，立即暂停并在对应 issue 下如实报告：
- 前置依赖任务未完成或上游产出文件缺失；
- 不修改只读源码就无法实现目标功能；
- 单卡显存不足（OOM），需要申请多卡或讨论等价配置；
- 云服务器数据盘剩余可用空间 `< 8 GB`；
- 实验跑出的核心指标与预期方向相反（**照实保留全部现场并汇报，严禁悄悄改参数重跑**）。

## 7. 思考投入分级（Effort）

常规数据处理、标准化评测与画图脚本使用中等推理档位（medium）；涉及模型内部特征提取 hook、梯度探针、坐标/张量对齐等容易「代码不报错但数值逻辑静默算错」的高风险任务，必须开启高推理档位（high）并编写单元测试或对齐断言。
