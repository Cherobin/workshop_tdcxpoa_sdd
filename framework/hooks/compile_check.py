#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""PostToolUse · Compilação após cada edição.

Roda o comando de build do config e, se falhar, devolve só as primeiras N
linhas de erro ao modelo (log cheio é onde mais se desperdiça token).
O tool JÁ rodou neste ponto — isto é feedback, não bloqueio; exit 2 apenas
mostra o stderr ao modelo.

Wire:
  "PostToolUse": [{ "matcher": "Edit|Write|MultiEdit|NotebookEdit",
     "hooks": [{ "type": "command", "command": "python .sdd/hooks/compile_check.py" }] }]
"""
import subprocess, sys
from _common import load_config, warn

def main():
    cfg = load_config().get("build") or {}
    cmd = (cfg.get("command") or "").strip()
    if not cmd:
        sys.exit(0)                       # não configurado -> no-op
    max_lines = int(cfg.get("max_error_lines", 3))

    try:
        proc = subprocess.run(cmd, shell=True, capture_output=True, text=True, timeout=300)
    except subprocess.TimeoutExpired:
        print("build: timeout (300s) — verifique se o comando está escopado ao módulo afetado.",
              file=sys.stderr)
        sys.exit(2)
    except Exception as e:
        warn(f"não consegui rodar o build ({e}).")
        sys.exit(0)

    if proc.returncode == 0:
        sys.exit(0)                       # compilou -> silêncio

    out = (proc.stderr or "") + (proc.stdout or "")
    lines = [l for l in out.splitlines() if l.strip()]
    head = "\n".join(lines[:max_lines])
    print(f"BUILD FALHOU após a edição. Primeiros erros:\n{head}", file=sys.stderr)
    sys.exit(2)

if __name__ == "__main__":
    try:
        main()
    except SystemExit:
        raise
    except Exception as e:
        warn(f"compile_check falhou ({e}); seguindo sem bloquear.")
        sys.exit(0)
