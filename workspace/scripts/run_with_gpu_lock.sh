#!/usr/bin/env bash
# 功能：在单卡/受限算力云服务器上串行加锁运行实验，自动记录日志与 run.meta.json 元数据。
# 输入：$1 = 实验名称 (EXP_NAME)，后续参数 ($2...) = 实际要执行的训练或评测命令。
# 输出：workspace/runs/<EXP_NAME>/stdout.log 与 workspace/runs/<EXP_NAME>/run.meta.json。

set -euo pipefail

if [ "$#" -lt 2 ]; then
  echo "用法: bash workspace/scripts/run_with_gpu_lock.sh <EXP_NAME> <COMMAND...>" >&2
  echo "示例: bash workspace/scripts/run_with_gpu_lock.sh exp_baseline_s0 python train.py --seed 0" >&2
  exit 1
fi

EXP_NAME="$1"
shift

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
# shellcheck source=../env.sh
source "$SCRIPT_DIR/../env.sh"

RUN_DIR="$REPO_DIR/workspace/runs/$EXP_NAME"
LOCK_FILE="$REPO_DIR/workspace/runs/.gpu.lock"
LOG_FILE="$RUN_DIR/stdout.log"
META_FILE="$RUN_DIR/run.meta.json"

mkdir -p "$RUN_DIR"

GIT_SHA="$(git -C "$REPO_DIR" rev-parse HEAD 2>/dev/null || echo "untracked")"
GPU_INFO="$(nvidia-smi --query-gpu=name,memory.total --format=csv,noheader 2>/dev/null | paste -sd ';' - || echo "unknown")"
START_TIME="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
CMD_STR="$*"

echo "[$(date +"%F %T")] 等待获取 GPU 锁: $LOCK_FILE"
echo "[$(date +"%F %T")] 实验目录: $RUN_DIR"

(
  flock -x 9
  ACTUAL_START="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
  set +e
  "$@" >"$LOG_FILE" 2>&1
  EXIT_CODE=$?
  set -e
  END_TIME="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"

  python3 - "$META_FILE" "$EXP_NAME" "$CMD_STR" "$GIT_SHA" "$GPU_INFO" "$START_TIME" "$ACTUAL_START" "$END_TIME" "$$" "$EXIT_CODE" <<'PY'
import json, sys
_, meta_path, exp, cmd, sha, gpu, queued_at, started_at, ended_at, pid, rc = sys.argv
meta = {
    "experiment": exp,
    "command": cmd,
    "git_commit": sha,
    "gpu": gpu,
    "pid": int(pid),
    "queued_at_utc": queued_at,
    "started_at_utc": started_at,
    "ended_at_utc": ended_at,
    "exit_code": int(rc),
}
with open(meta_path, "w", encoding="utf-8") as f:
    json.dump(meta, f, indent=2, ensure_ascii=False)
PY

  exit "$EXIT_CODE"
) 9>"$LOCK_FILE"
