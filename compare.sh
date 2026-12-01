#!/usr/bin/env bash
# Times `biome lint` on one tiny file with Biome 2.6.8 and 2.6.9,
# and prints how long each spends in the initial scan_folder step.
set -euo pipefail
cd "$(dirname "$0")"
ms() { local s; s=$(date +%s%N); "$@" >/dev/null 2>&1 || true; echo $(( ($(date +%s%N) - s) / 1000000 )); }
for v in 268 269; do
  bin="node_modules/biome-$v/bin/biome"
  runs=$(for _ in 1 2 3; do printf '%sms ' "$(ms "$bin" lint src/index.ts)"; done)
  log=$(mktemp)
  "$bin" lint --log-level=tracing --log-kind=json --log-file="$log" src/index.ts >/dev/null 2>&1 || true
  scan=$(grep '"name":"scan_folder"' "$log" | grep '"message":"close"' | grep -o '"time.busy":"[^"]*"' | cut -d'"' -f4)
  rm -f "$log"
  echo "$("$bin" --version | tr -d '\n'): lint ${runs}| scan_folder ${scan}"
done
