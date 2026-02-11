# QMD Acceptance and Patch Snippets

## A) Gateway patch payload (raw JSON)

Replace `/ABS/PATH/TO/qmd` before applying.

```json
{
  "memory": {
    "backend": "qmd",
    "qmd": {
      "command": "/ABS/PATH/TO/qmd",
      "update": {
        "onBoot": false
      },
      "limits": {
        "timeoutMs": 60000
      }
    }
  },
  "env": {
    "vars": {
      "HF_ENDPOINT": "https://hf-mirror.com",
      "MODEL_ENDPOINT": "https://hf-mirror.com"
    }
  }
}
```

## B) Warmup command

```bash
XDG_CONFIG_HOME="$HOME/.openclaw/agents/main/qmd/xdg-config" \
XDG_CACHE_HOME="$HOME/.openclaw/agents/main/qmd/xdg-cache" \
"/ABS/PATH/TO/qmd" query "openclaw qmd warmup" --json -n 1
```

## C) Hard acceptance checklist

1) `openclaw memory status --json` reports QMD backend/provider.

2) `memory_search` returns:

- `provider: "qmd"`
- `model: "qmd"`
- and a real hit from memory files.

3) No fallback indicators in logs:

- no `spawn qmd ENOENT`
- no `qmd memory failed; switching to builtin index`
- no `No API key found for provider ...` during memory recall.
