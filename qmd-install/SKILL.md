---
name: qmd-install
description: Configure OpenClaw memory to use QMD reliably in one pass, including baseline config patch, startup-safe defaults, warmup, and acceptance checks. Use when users ask to install/fix/validate QMD memory backend, memory_search shows provider API key errors despite backend=qmd, or OpenClaw falls back from QMD to builtin memory.
---

# QMD Install

Apply this workflow to install or repair QMD-backed memory for OpenClaw.

## 1) Preflight

- Confirm OpenClaw is installed and reachable.
- Confirm `qmd` exists. Prefer absolute path to avoid service PATH drift:
  - First choice: `command -v qmd`
  - Common fallback: `~/.bun/bin/qmd`
- If `qmd` is missing, install QMD first, then continue.

## 2) Apply the proven baseline (6 points)

Set all of these together:

1. `memory.backend = "qmd"`
2. `memory.qmd.command = "<absolute-qmd-path>"`
3. `memory.qmd.update.onBoot = false`
4. `memory.qmd.limits.timeoutMs = 60000`
5. `env.vars.HF_ENDPOINT = "https://hf-mirror.com"`
6. `env.vars.MODEL_ENDPOINT = "https://hf-mirror.com"`

Use one patch operation (gateway `config.patch`, `raw`) so restart happens once and state is consistent.

## 3) Warm up QMD once

Run one query in the same XDG context OpenClaw uses to trigger first-model download and avoid timeout fallback on first recall.

Use:

```bash
XDG_CONFIG_HOME="$HOME/.openclaw/agents/main/qmd/xdg-config" \
XDG_CACHE_HOME="$HOME/.openclaw/agents/main/qmd/xdg-cache" \
"<absolute-qmd-path>" query "openclaw qmd warmup" --json -n 1
```

If it downloads reranker/embedding models, wait until complete.

## 4) Acceptance (must pass both)

- Run `openclaw memory status --json`
  - Expect backend/provider to be QMD (not builtin).
- Run `memory_search` with a known keyword from `MEMORY.md` or `memory/*.md`
  - Expect response fields `provider: "qmd"` and `model: "qmd"`.
  - Must not return `disabled: true` or provider API key errors.

## 5) If it still fails

Read gateway logs and classify by symptom:

- `spawn qmd ENOENT`
  - Fix `memory.qmd.command` to absolute path.
  - Ensure gateway runtime PATH can execute that binary.
- `qmd query ... timed out`
  - Increase `memory.qmd.limits.timeoutMs` (60000 already recommended).
  - Re-run warmup query and wait for model download completion.
- `No API key found for provider openai/google/voyage`
  - This usually means QMD path failed and system fell back to builtin memory.
  - Fix the upstream QMD failure instead of adding embedding keys.

## 6) Notes

- Prefer `onBoot=false` on weaker or bandwidth-constrained hosts to avoid cold-start spikes.
- Keep `memory.qmd.command` absolute permanently; do not rely on interactive shell PATH.
- Use `references/qmd-acceptance.md` for copy-paste patch templates and quick checks.
