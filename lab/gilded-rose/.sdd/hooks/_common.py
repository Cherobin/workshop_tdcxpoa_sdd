# -*- coding: utf-8 -*-
"""Helpers compartilhados pelos hooks e validadores do harness SDD.

Decisões de robustez embutidas aqui:
  * raiz do repo é derivada de __file__ (não do cwd) -> funciona de qualquer lugar;
  * a task ativa vem de um ARQUIVO (.sdd/current-task), não de env var — porque
    hooks herdam o ambiente do PROCESSO do Claude Code, fixado no launch, e não
    mudam por-task dentro da mesma sessão;
  * o matcher de glob entende ** de verdade (fnmatch puro trata '/' como qualquer
    char e vaza escopo);
  * o path do tool é normalizado para relativo-ao-repo, não via os.path.relpath
    contra o cwd (que pode divergir e virar '../...').
"""
import json, os, re, sys
from pathlib import Path

# hooks/_common.py -> parents[0]=hooks, [1]=.sdd, [2]=raiz do repo
REPO_ROOT = Path(__file__).resolve().parents[2]
SDD = REPO_ROOT / ".sdd"


def load_config():
    cfg_path = SDD / "config.yaml"
    if not cfg_path.exists():
        return {}
    try:
        import yaml
        return yaml.safe_load(cfg_path.read_text(encoding="utf-8")) or {}
    except ModuleNotFoundError:
        warn("PyYAML não instalado — rode `pip install pyyaml`. Hooks em modo seguro (no-op).")
        return {}
    except Exception as e:
        warn(f"config.yaml inválido ({e}). Hooks em modo seguro.")
        return {}


def active_task_id():
    f = SDD / "current-task"
    if not f.exists():
        return None
    for line in f.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if line and not line.startswith("#"):
            return line
    return None


def load_task(task_id):
    """Resolve o manifesto da task. Duas fontes, mesma forma de dict:
      1. .sdd/tasks/<id>.yaml           (manifesto clássico)
      2. @Spec/@AC no código (lombok)   (spec-as-annotation) — fallback

    O resto do harness (scope_guard, acceptance_gate, context pack) consome o
    dict e não sabe de onde veio: a anotação Java vira o MESMO manifesto."""
    if not task_id:
        return None
    p = SDD / "tasks" / f"{task_id}.yaml"
    if p.exists():
        import yaml
        return yaml.safe_load(p.read_text(encoding="utf-8"))
    return _load_task_from_annotation(task_id)


def _load_task_from_annotation(task_id):
    """Fallback lombok-style: varre as fontes de @Spec (config sdd.annotation_sources)
    e gera o manifesto em memória. Falha-aberto: nunca derruba o hook."""
    try:
        import importlib.util
        mod_path = SDD / "sdd_annotations.py"
        if not mod_path.exists():
            return None
        spec = importlib.util.spec_from_file_location("sdd_annotations", mod_path)
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
        return mod.manifest_for_task(task_id)
    except Exception as e:
        warn(f"load_task via anotação falhou ({e}).")
        return None


def read_tool_path(evt):
    """Extrai o caminho do arquivo do payload do tool, cobrindo
    Edit / Write / MultiEdit (file_path) e NotebookEdit (notebook_path)."""
    ti = (evt or {}).get("tool_input", {}) or {}
    return ti.get("file_path") or ti.get("notebook_path") or ti.get("path")


def rel_to_repo(path):
    """Normaliza para caminho POSIX relativo à raiz do repo, robusto a
    caminho absoluto, cwd divergente e separador do Windows."""
    if path is None:
        return None
    p = Path(str(path).replace("\\", "/"))
    try:
        if not p.is_absolute():
            p = (Path.cwd() / p)
        rel = p.resolve().relative_to(REPO_ROOT)
        return str(rel).replace("\\", "/")
    except Exception:
        # fora do repo (ou irresolvível): devolve normalizado, marcando como externo
        return str(path).replace("\\", "/")


def _glob_to_re(pattern):
    pat = str(pattern).replace("\\", "/")
    i, n, out = 0, len(pattern), ["^"]
    pat = pat
    while i < n:
        c = pat[i]
        if c == "*":
            if pat[i:i+3] == "**/":
                out.append("(?:.*/)?"); i += 3; continue
            if pat[i:i+2] == "**":
                out.append(".*"); i += 2; continue
            out.append("[^/]*"); i += 1
        elif c == "?":
            out.append("[^/]"); i += 1
        else:
            out.append(re.escape(c)); i += 1
    out.append("$")
    return re.compile("".join(out))


def glob_match(rel_path, pattern):
    """True se rel_path casa com o glob (com suporte real a **)."""
    if rel_path is None:
        return False
    return _glob_to_re(pattern).match(rel_path.replace("\\", "/")) is not None


def path_allowed(rel_path, patterns):
    return any(glob_match(rel_path, p) for p in (patterns or []))


def read_event():
    """Lê o JSON do hook no stdin; {} se vazio/inválido (nunca derruba o hook)."""
    try:
        raw = sys.stdin.read()
        return json.loads(raw) if raw.strip() else {}
    except Exception:
        return {}


def warn(msg):
    print(f"[sdd] {msg}", file=sys.stderr)


def block(msg):
    """Imprime no stderr e sai com exit 2 (bloqueia / força continuação)."""
    print(msg, file=sys.stderr)
    sys.exit(2)
