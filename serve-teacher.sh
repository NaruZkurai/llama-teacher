#!/usr/bin/env bash
# Serve the TEACHER model (27B / patched-30B Bonsai ternary GGUF) as the
# anchoring server for student training.
#
# Uses the gigatoken llama.cpp fork (llama-direct-token-input) — the runtime the
# Bonsai ternary GGUFs (Q1_0/Q2_0 blocks) are built for and the only one with the
# direct-token-input / logit_bias support the teacher loop needs.
#
# Configure via environment variables (or edit the defaults below):
#   LLAMA_BIN  path to llama-server (default: ./gitrepos/llama-direct-token-input/build/bin/llama-server)
#   MODEL      path to teacher .gguf (default: ./bones/bonsai-30b-patched.gguf)
#   ALIAS      model id the server exposes (default: bonsai-30b)
#   PORT       listen port (default: 6464)
#   CTX        context size (default: 65536)
#   NGL        layers on GPU (default: 99 = all)
#   PARALLEL   concurrent slots (default: 2)
set -euo pipefail

cd "$(dirname "$0")"

LLAMA_BIN="${LLAMA_BIN:-$(pwd)/../llama-direct-token-input/build/bin/llama-server}"
MODEL="${MODEL:-$(pwd)/bones/bonsai-30b-patched.gguf}"
ALIAS="${ALIAS:-bonsai-30b}"
PORT="${PORT:-6464}"
CTX="${CTX:-65536}"
NGL="${NGL:-99}"
PARALLEL="${PARALLEL:-2}"

if [ ! -x "$LLAMA_BIN" ]; then
  echo "llama-server not found (LLAMA_BIN=${LLAMA_BIN})." >&2
  exit 1
fi
if [ ! -f "$MODEL" ]; then
  echo "teacher model not found (MODEL=${MODEL}). Copy the patched 30B GGUF to bones/." >&2
  exit 1
fi

echo "teacher server: ${ALIAS} on :${PORT}  (${MODEL})  ngl=${NGL} ctx=${CTX}"
exec "$LLAMA_BIN" \
  -m "$MODEL" \
  --alias "$ALIAS" \
  --jinja \
  -ngl "$NGL" \
  --no-kv-offload \
  -c "$CTX" \
  --parallel "$PARALLEL" \
  --host 0.0.0.0 \
  --port "$PORT"
