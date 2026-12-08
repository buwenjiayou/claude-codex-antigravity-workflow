# Research Multi-Agent Workflow (Claude + Codex + Antigravity)

一套面向**深度学习 / AI 科研论文**（尤其适合补实验、严谨统计验证与投稿冲刺阶段）的工程化多智能体协作模板。

它借鉴软件工程中的**职责分离（Separation of Duties）**、**契约驱动开发**与 **GitHub Issue / PR 异步代码审查**机制，将 Claude、Codex 和 Antigravity 按照各自的能力长板精准落位，并针对**云服务器租卡跑实验（配合 `gh` CLI）**的科研日常做了专门优化。

---

## 为什么科研论文需要「工程化多智能体」？

在论文进入密集实验与数据核验阶段时，「人 + 单一 AI 聊天框」很容易踩进三个坑：

1. **上下文污染与幻觉迎合**：对话越长，模型越容易遗忘早期的公平评测约束，甚至顺着研究者的期待把统计上不显著的微小波动美化成「明显正向趋势」。
2. **实验痕迹散乱、难以复现**：顺手改过一次超参、换过一次脚本路径、删过一次跑崩的日志，两周后写论文时再也拼不出完整证据链。
3. **黑盒焦虑与精力错配**：要么自己沦为给 AI 粘代码、看报错的搬运工；要么全盘交给 Agent 狂写脚本，最后连自己论文里的指标是怎么算出来的都不敢打包票。

本工作流用两条工程原则解决上述痛点：
- **制定标准的人不亲自写实验代码，写代码跑实验的人不能自己验收合并。**
- **三方不共享会话记忆，一切契约、数据溯源与审查意见通过 GitHub（`gh` CLI）与磁盘元数据显性留痕。**

---

## 三方分工与协作架构

```mermaid
flowchart TD
    User["👤 人类研究者<br/>算力预算 · 重大红线拍板 · 最终学术决策"]
    Claude["🧠 Claude（总负责人 / CLAUDE.md）<br/>拆解 Issue · 统计预注册 · 独立重算审 PR · 论文叙事"]
    Codex["⚙️ Codex（执行工程师 / AGENTS.md）<br/>切分支 · 写包装脚本 · GPU 加锁跑实验 · 按模板提 PR"]
    Agy["🔍 Antigravity（独立汇报人 / GEMINI.md）<br/>仓库只读 · 按需点名介入 · 三段式拆解与审稿压力测试"]
    GH[("📦 GitHub 仓库 + 云服务器数据盘<br/>Issues / PRs / resolved_config / run.meta.json")]

    User -->|"确立课题约束 & 审批 needs-user-approval"| Claude
    Claude -->|"1. 派发含事前判读规则的 Issue"| GH
    GH -->|"2. gh issue view 领单"| Codex
    Codex -->|"3. 跑通实验、落盘元数据并提 PR"| GH
    GH -->|"4. 独立读取原始结果重算 & 8 项清单核验"| Claude
    Claude -->|"常规 PR 自动合并 / 重大事项打标签请示"| User
    User -.->|"随时点名：帮我拆解某个 PR / Issue"| Agy
    GH -.->|"gh 拉取全量上下文与原始数据"| Agy
    Agy -.->|"改了什么 · 为什么合理 · 审稿人攻击点"| User
```

### 为什么选这三个工具搭配？

| 角色 | 规范文件 | 模型特长 | 核心职责与硬边界 |
|---|---|---|---|
| **总负责人** | `CLAUDE.md` | 长链路逻辑推理、复杂规范遵循、批判性审查、统计与学术叙事 | 制定预注册方案、派发完备 Issue、**独立重算原始数据**审查 PR；**严禁亲自写正式实验代码** |
| **执行工程师** | `AGENTS.md` | 代码生成精度、终端环境操控、自动化脚本调试、契约化执行 | 按 Issue 开分支、在统一环境下加 GPU 锁跑实验、强制落盘配置与哈希元数据；**无任何合并权限** |
| **独立汇报人** | `GEMINI.md` | 跨文档与跨工单全局上下文整合、化繁为简的结构化讲解、宏观审视 | 默认静默不阻塞流程；被点名时拉取一手代码 diff 与结果数据，输出**三分钟精讲 + 审稿人攻击点预判**；**仓库严格只读** |

---

## 为什么特别适合「云服务器跑实验」？

大多数深度学习研究者都在云服务器（如 AutoDL、矩池云、Lambda 或实验室远程集群）上租 GPU 跑实验。这套模板针对云服务器场景做了专门适配：

- **一行 `gh` 打通终端异步交接**：在云服务器上配置好 GitHub CLI（`gh auth login`）后，三个工具直接在服务器终端内查看 Issue、拉取 diff、提交分支、发表审查评论与合并 PR，无需在本地浏览器和远程服务器之间反复搬运上下文。
- **断连不丢状态、换卡无缝续接**：云服务器常面临后台长任务挂机、SSH 断连，甚至为了省钱关机换实例。因为所有任务进度、实验配置（`resolved_config.yaml`）和校验信息（`run.meta.json`）都沉淀在 Git 与数据盘里，不依赖易失的聊天窗口，换台新机器也能立刻接力。
- **防爆系统盘 + 单卡防撞车**：内置 `workspace/env.sh` 将 PyTorch / HuggingFace / Pip / Conda 缓存统一导向大容量数据盘；内置 `flock` GPU 文件锁包装脚本，防止多任务意外并发挤爆显存。

---

## 目录结构说明

```text
research-multi-agent-workflow/
├── PROTOCOL.md                                # 顶层共同宪法（优先级最高：权限矩阵、分级合并、实验与统计红线）
├── CLAUDE.md                                  # Claude 角色规范（含 8 项强制 PR 审查清单与派单门槛）
├── AGENTS.md                                  # Codex 角色规范（含留痕标准、GPU 锁范式、PR 模板与熔断条件）
├── GEMINI.md                                  # Antigravity 角色规范（含 gh 全量取数清单与三段式精讲结构）
├── .github/
│   ├── ISSUE_TEMPLATE/experiment_task.md      # 标准实验工单模板（强制包含「看结果前的判读规则」）
│   └── pull_request_template.md               # 标准实验交付 PR 模板（强制要求一键复现命令与数字溯源表）
└── workspace/
    ├── env.sh                                 # 云服务器统一环境与数据盘缓存隔离入口
    ├── scripts/run_with_gpu_lock.sh           # 带 GPU 文件锁、nohup 守护与元数据记录的启动包装脚本
    ├── runs/                                  # 存放每次实验的日志、展开配置与 run.meta.json（权重已被 .gitignore 拦截）
    └── reports/
        ├── machine.template.md                # 云服务器硬件、配额与批次差异摸底报告模板
        ├── preregistration.template.md        # 统计方案预注册模板（锁种子、防测试集泄漏、定检验方法与措辞）
        └── narrative_decision.template.md     # 论文叙事与主张变更决策记录模板
```

---

## 5 分钟快速上手指南

### 1. 初始化你的私有科研仓库
将本模板复制为你的新课题仓库（建议科研进行中使用 GitHub **Private** 私有仓库，避免双盲泄露）：

```bash
git init
git add .
git commit -m "chore(#0): 初始化多智能体科研协作工作流模板"
```

### 2. 在云服务器上配置 `gh` CLI
登录你的 GPU 云服务器，安装并登录 GitHub CLI，同时创建重大事项审批标签：

```bash
# Ubuntu / Debian（如 AutoDL 基础镜像）安装 gh
apt-get update && apt-get install -y gh

# 登录账号（推荐使用细粒度 Personal Access Token）
gh auth login

# 在仓库下创建分级审批标签
gh label create "needs-user-approval" --color "D93F0B" --description "重大事项：需人类研究者明确同意后方可合并"
```

### 3. 填入你的课题信息（只需改 4 处占位符）
1. **`PROTOCOL.md` 第 1 节**：填入目标会议/截稿时间、核心验证主题与硬约束（如锁定的随机种子列表）。
2. **`workspace/env.sh`**：确认云服务器大容量数据盘挂载路径（默认按 `/root/autodl-tmp` 示范，可按需修改）。
3. **`GEMINI.md` 第 4 节**：填入你的研究领域背景，定制最舒服的讲解深度。
4. **首轮启动**：
   - 让 **Claude** 先阅读 `PROTOCOL.md` 与 `CLAUDE.md`，参考 `workspace/reports/preregistration.template.md` 起草预注册统计方案，并拆解出 `#1 机器摸底与环境自检` 的 GitHub Issue；
   - 让 **Codex** 阅读 `PROTOCOL.md` 与 `AGENTS.md`，认领 `#1` 跑通环境并提交第一个 PR；
   - 让 **Claude** 按 8 项清单独立复核并合并；
   - 随时点名 **Antigravity**（参考 `GEMINI.md`）：*「帮我讲一下 PR #1 做了什么、还有哪些隐患」*。

---

## 适用边界与使用建议

- **最适合的阶段**：核心 Idea 已经初步跑通，进入**系统性补实验、多种子统计显著性验证、消融对比、审稿意见回复（Rebuttal / 转投改写）**的中后期攻坚阶段。
- **不太适合的阶段**：从零到一、一天推翻三次想法的极早期自由探索阶段（此时完整走 Issue → PR → 预注册的「工程税」偏高，建议先轻量化试错，假设收敛后再启用本协议锁死底线）。

---

## License

本项目采用 [MIT License](./LICENSE) 开源，欢迎自由裁剪并应用到你的科研工作流中。
