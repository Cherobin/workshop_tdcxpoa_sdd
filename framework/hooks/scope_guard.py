#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""PreToolUse · Guarda de escopo.

Bloqueia (exit 2) qualquer edição fora dos `arquivos_permitidos` da task ativa,
ANTES de acontecer. A mensagem no stderr volta para o modelo.

Wire em .claude/settings.json:
  "PreToolUse": [{ "matcher": "Edit|Write|MultiEdit|NotebookEdit",
     "hooks": [{ "type": "command", "command": "python .sdd/hooks/scope_guard.py" }] }]

Falha-aberto: se o próprio hook quebrar, avisa e deixa passar — um bug no
harness nunca deve travar o agente. O bloqueio é só a decisão de escopo.
"""
import sys
from _common import (read_event, active_task_id, load_task, read_tool_path,
                     rel_to_repo, path_allowed, load_config, warn, block)


def main():
    evt = read_event()
    path = read_tool_path(evt)
    if not path:                      # tool sem caminho (ex.: Bash) — não é nosso caso
        sys.exit(0)

    rel = rel_to_repo(path)
    task_id = active_task_id()
    cfg = (load_config().get("scope_guard") or {})
    policy = cfg.get("on_no_active_task", "warn")

    task = load_task(task_id)
    if task is None:
        if policy == "block":
            block(f"BLOQUEADO: nenhuma task ativa em .sdd/current-task — não sei o escopo de '{rel}'.")
        if policy == "warn":
            warn(f"sem task ativa; edição de '{rel}' liberada sem checagem de escopo.")
        sys.exit(0)

    allowed = task.get("arquivos_permitidos", [])
    if path_allowed(rel, allowed):
        sys.exit(0)

    block(
        f"BLOQUEADO: {rel} está fora do escopo da {task.get('id', task_id)}.\n"
        f"Permitidos: {allowed}\n"
        f"Se a mudança é mesmo necessária, pare e peça para ampliar o manifesto — não edite fora."
    )


if __name__ == "__main__":
    try:
        main()
    except SystemExit:
        raise
    except Exception as e:               # falha-aberto
        warn(f"scope_guard falhou ({e}); edição liberada por segurança.")
        sys.exit(0)
