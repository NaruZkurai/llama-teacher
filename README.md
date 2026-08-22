# llama-teacher

Standalone serving runtime for the **teacher** model (a 27B / patched-30B Bonsai
ternary GGUF) served through the gigatoken llama.cpp fork
(`NaruZkurai/llama-direct-token-input`).

The teacher is the big model that anchors student training: at each step it does
the `task`, emits one top-k token distribution, and the 4B student is trained to
reproduce that curve. This repo keeps the teacher server launcher + layout
self-contained, independent of the pithagoras tree, so the teacher box
(`192.168.2.64`) can run it standalone.

## Layout

```
serve-teacher.sh   launcher for the teacher llama-server
bones/             model files (ternary GGUF + checkpoints) live here
output/            live state the teacher streams (topk-curve, history)
```

## Runtime

Uses the built gigatoken fork binary (must support the ternary `Q1_0`/`Q2_0`
GGUF blocks the Bonsai models are exported with):

```
./gitrepos/llama-direct-token-input/build/bin/llama-server
```

The teacher also needs `logit_bias` / direct-token-input support so the student
loop can pin/narrow its output distribution (see llama-direct-token-input).

## Run

```bash
./serve-teacher.sh                    # defaults below → :6464
MODEL=/path/to/bonsai-30b.gguf ./serve-teacher.sh
PORT=6465 ./serve-teacher.sh
```

Env vars (see top of `serve-teacher.sh`):

| Var        | Default                                          |
|------------|--------------------------------------------------|
| `LLAMA_BIN`| `./gitrepos/llama-direct-token-input/build/bin/llama-server` |
| `MODEL`    | `./bones/bonsai-30b-patched.gguf`                |
| `ALIAS`    | `bonsai-30b`                                     |
| `PORT`     | `6464`                                           |
| `CTX`      | `65536`                                          |
| `NGL`      | `99` (all layers offloaded)                      |
| `PARALLEL` | `2`                                              |

## Notes

- Default model path points at `bones/bonsai-30b-patched.gguf`; copy the
  patched 30B GGUF (produced by `patch_gguf_ternary.py`) here.
- Offload weights to GPU (`-ngl 99`), keep KV cache on CPU
  (`--no-kv-offload`) so the big model fits VRAM shared with desktop/VRChat.
- Teacher tokenize/endpoint: `http://<box>:6464` (OpenAI-compatible), with
  `/tokenize` used by the pre-tokenizer.
