#!/usr/bin/env bash
# SDD framework installer — materializa a fonte neutra framework/ no layout da sua ferramenta.
# Uso:  ./install.sh --<tool>  [--dest <dir>]
#   tools: claude | windsurf | cursor | opencode | copilot | cline | roo | kilo | aider
set -euo pipefail

TOOLS="claude windsurf cursor opencode copilot cline roo kilo aider"
TOOL=""; DEST="."
while [ $# -gt 0 ]; do
  case "$1" in
    --claude|--windsurf|--cursor|--opencode|--copilot|--cline|--roo|--kilo|--aider) TOOL="${1#--}";;
    --dest) DEST="$2"; shift;;
    *) echo "arg desconhecido: $1"; exit 2;;
  esac; shift
done
[ -n "$TOOL" ] || { echo "escolha a ferramenta: $(echo "$TOOLS" | sed 's/ / | --/g; s/^/--/')"; exit 2; }

ROOT="$(cd "$(dirname "$0")" && pwd)"
SRC="$ROOT/framework"
SKILLS="$ROOT/skills"
[ -d "$SRC/commands" ] || { echo "fonte neutra não encontrada em $SRC"; exit 1; }
cd "$DEST"

if [ "$DEST" != "." ]; then
  [ -f AGENTS.md ] || [ ! -f "$ROOT/AGENTS.md" ] || cp "$ROOT/AGENTS.md" AGENTS.md
  [ -f EVIDENCE.md ] || [ ! -f "$ROOT/EVIDENCE.md" ] || cp "$ROOT/EVIDENCE.md" EVIDENCE.md
  for d in skills reference shared; do
    if [ -d "$ROOT/$d" ] && [ ! -d "$d" ]; then
      mkdir -p "$d"
      cp -R "$ROOT/$d"/. "$d"/
    fi
  done
fi

# remove o primeiro bloco de frontmatter (---...---) e devolve só o corpo
strip_fm() { awk 'f{print;next} /^---[[:space:]]*$/{c++; if(c==2){f=1}}' "$1"; }
# substitui os caminhos .windsurf/* pelo layout do alvo (ordem: do mais específico ao pelado)
# args: <file> <cmdDir> <rulDir> <scriptsDir> <baseDir>
sub() { sed -e "s#\.windsurf/workflows#$2#g" -e "s#\.windsurf/rules#$3#g" \
            -e "s#\.windsurf/scripts#$4#g" -e "s#\.windsurf/#$5/#g" -e "s#\.windsurf#$5#g" "$1"; }

case "$TOOL" in
  windsurf)
    mkdir -p .windsurf/workflows .windsurf/rules .windsurf/scripts
    cp "$SRC"/commands/*.md .windsurf/workflows/   # já no formato windsurf (description/trigger)
    cp "$SRC"/rules/*.md    .windsurf/rules/
    cp "$SRC"/scripts/*     .windsurf/scripts/ 2>/dev/null || true
    echo "✓ instalado em .windsurf/ (workflows + rules + scripts)"
    ;;
  cursor)
    mkdir -p .cursor/commands .cursor/rules .cursor/scripts
    for f in "$SRC"/commands/*.md; do
      sub "$f" ".cursor/commands" ".cursor/rules" ".cursor/scripts" ".cursor" > ".cursor/commands/$(basename "$f")"
    done
    for f in "$SRC"/rules/*.md; do
      { echo "---"; echo "alwaysApply: true"; sed -n '/^---$/,/^---$/p' "$f" | grep -E '^description:' || true; echo "---"; strip_fm "$f"; } \
        > ".cursor/rules/$(basename "${f%.md}").mdc"
    done
    cp "$SRC"/scripts/* .cursor/scripts/ 2>/dev/null || true
    echo "✓ instalado em .cursor/ (commands + rules/*.mdc + scripts)"
    ;;
  claude)
    mkdir -p .claude/commands .claude/scripts
    for f in "$SRC"/commands/*.md; do
      sub "$f" ".claude/commands" "CLAUDE.md" ".claude/scripts" ".claude" > ".claude/commands/$(basename "$f")"
    done
    cp "$SRC"/scripts/* .claude/scripts/ 2>/dev/null || true
    # regras always-on -> CLAUDE.md único (mecanismo do Claude Code)
    {
      echo "# Regras do projeto — SDD"
      echo
      echo "> Gerado por install.sh a partir de framework/rules/. Sempre em contexto (equivalente ao trigger: always_on)."
      for f in "$SRC"/rules/*.md; do echo; strip_fm "$f"; echo; done
    } > CLAUDE.md
    # camada de hooks pre/post (Python, sem speclok) — só o Claude Code tem settings.json hooks
    mkdir -p .sdd/hooks
    cp "$SRC"/hooks/*.py .sdd/hooks/
    [ -f .sdd/config.yaml ]  || cp "$SRC"/hooks/sdd.config.example.yaml .sdd/config.yaml
    [ -f .sdd/current-task ] || : > .sdd/current-task
    if [ -f .claude/settings.json ]; then STG=.claude/settings.sdd.json; HNOTE=" (settings.json já existe → gravei settings.sdd.json, faça merge do bloco hooks)"; else STG=.claude/settings.json; HNOTE=""; fi
    cat > "$STG" <<'JSON'
{
  "hooks": {
    "PreToolUse": [
      { "matcher": "Edit|Write|MultiEdit|NotebookEdit",
        "hooks": [{ "type": "command", "command": "python .sdd/hooks/scope_guard.py" }] }
    ],
    "PostToolUse": [
      { "matcher": "Edit|Write|MultiEdit|NotebookEdit",
        "hooks": [{ "type": "command", "command": "python .sdd/hooks/compile_check.py" }] }
    ]
  }
}
JSON
    echo "✓ instalado: .claude/commands/ + .claude/scripts/ + CLAUDE.md + hooks pre/post em .sdd/hooks/ + settings$HNOTE"
    ;;
  opencode)
    mkdir -p .opencode/commands .opencode/scripts
    for f in "$SRC"/commands/*.md; do
      sub "$f" ".opencode/commands" "AGENTS.md" ".opencode/scripts" ".opencode" > ".opencode/commands/$(basename "$f")"
    done
    cp "$SRC"/scripts/* .opencode/scripts/ 2>/dev/null || true
    # regras always-on -> AGENTS.md (instruções nativas do OpenCode), em bloco gerido idempotente
    MARK="<!-- SDD-RULES (gerado pelo install — não edite à mão) -->"
    [ -f AGENTS.md ] && awk -v m="$MARK" 'index($0,m){exit} {print}' AGENTS.md > AGENTS.md.tmp || : > AGENTS.md.tmp
    {
      cat AGENTS.md.tmp
      echo "$MARK"
      echo
      echo "## SDD — regras always-on"
      for f in "$SRC"/rules/*.md; do echo; strip_fm "$f"; echo; done
    } > AGENTS.md
    rm -f AGENTS.md.tmp
    # skills -> .opencode/skills/ (descoberta nativa de skills do OpenCode)
    if [ -d "$SKILLS" ]; then mkdir -p .opencode/skills; cp -R "$SKILLS"/. .opencode/skills/; fi
    echo "✓ instalado: .opencode/commands/ + .opencode/scripts/ + .opencode/skills/ + regras no AGENTS.md (bloco gerido)"
    ;;
  copilot)
    mkdir -p .github/prompts .github/scripts
    for f in "$SRC"/commands/*.md; do
      sub "$f" ".github/prompts" ".github/copilot-instructions.md" ".github/scripts" ".github" \
        > ".github/prompts/$(basename "${f%.md}").prompt.md"   # Copilot exige extensão .prompt.md
    done
    cp "$SRC"/scripts/* .github/scripts/ 2>/dev/null || true
    # regras always-on -> .github/copilot-instructions.md (instruções nativas do Copilot)
    {
      echo "# Instruções do projeto — SDD"
      echo
      echo "> Gerado por install.sh a partir de framework/rules/. Sempre em contexto."
      for f in "$SRC"/rules/*.md; do echo; strip_fm "$f"; echo; done
    } > .github/copilot-instructions.md
    echo "✓ instalado: .github/prompts/*.prompt.md + .github/copilot-instructions.md + .github/scripts/"
    ;;
  cline)
    mkdir -p .clinerules/workflows .clinerules/scripts
    for f in "$SRC"/commands/*.md; do
      sub "$f" ".clinerules/workflows" ".clinerules" ".clinerules/scripts" ".clinerules" > ".clinerules/workflows/$(basename "$f")"
    done
    for f in "$SRC"/rules/*.md; do strip_fm "$f" > ".clinerules/$(basename "$f")"; done   # Cline lê todo .md em .clinerules/
    cp "$SRC"/scripts/* .clinerules/scripts/ 2>/dev/null || true
    echo "✓ instalado: .clinerules/workflows/ + .clinerules/*.md (rules) + .clinerules/scripts/"
    ;;
  roo)
    mkdir -p .roo/rules .roo/commands .roo/scripts
    for f in "$SRC"/commands/*.md; do
      sub "$f" ".roo/commands" ".roo/rules" ".roo/scripts" ".roo" > ".roo/commands/$(basename "$f")"
    done
    for f in "$SRC"/rules/*.md; do strip_fm "$f" > ".roo/rules/$(basename "$f")"; done
    cp "$SRC"/scripts/* .roo/scripts/ 2>/dev/null || true
    echo "✓ instalado: .roo/commands/ + .roo/rules/ + .roo/scripts/"
    ;;
  kilo)
    mkdir -p .kilo/rules .kilo/commands .kilo/scripts
    for f in "$SRC"/commands/*.md; do
      sub "$f" ".kilo/commands" ".kilo/rules" ".kilo/scripts" ".kilo" > ".kilo/commands/$(basename "$f")"
    done
    for f in "$SRC"/rules/*.md; do strip_fm "$f" > ".kilo/rules/$(basename "$f")"; done
    cp "$SRC"/scripts/* .kilo/scripts/ 2>/dev/null || true
    # skills -> .kilo/skills/ (descoberta nativa de skills do Kilo; mesmas skills do OpenCode)
    if [ -d "$SKILLS" ]; then mkdir -p .kilo/skills; cp -R "$SKILLS"/. .kilo/skills/; fi
    echo "✓ instalado: .kilo/commands/ + .kilo/rules/ + .kilo/scripts/ + .kilo/skills/"
    ;;
  aider)
    # Aider: regras nativas via CONVENTIONS.md. Não tem slash-command custom em markdown,
    # então os comandos vão como prompts para '/read' manual.
    mkdir -p .aider/commands .aider/scripts
    for f in "$SRC"/commands/*.md; do
      sub "$f" ".aider/commands" "CONVENTIONS.md" ".aider/scripts" ".aider" > ".aider/commands/$(basename "$f")"
    done
    cp "$SRC"/scripts/* .aider/scripts/ 2>/dev/null || true
    {
      echo "# CONVENTIONS — SDD"
      echo
      echo "> Gerado por install.sh a partir de framework/rules/. Carregue com: aider --read CONVENTIONS.md"
      echo "> (ou adicione \`read: CONVENTIONS.md\` ao .aider.conf.yml). Comandos-prompt em .aider/commands/ (use /read)."
      for f in "$SRC"/rules/*.md; do echo; strip_fm "$f"; echo; done
    } > CONVENTIONS.md
    echo "✓ instalado: CONVENTIONS.md (rules) + .aider/commands/ (prompts p/ /read) + .aider/scripts/"
    echo "  ↳ Aider não tem slash-command custom: adicione 'read: CONVENTIONS.md' ao .aider.conf.yml"
    ;;
esac
# objective packs (goal-driven) — tool-agnostic: vão pra reference/objectives/ no projeto.
# São os pacotes de diagnóstico built-in que /objective-to-sdd consome (já vêm prontos).
if [ -d "$SRC/reference/objectives" ]; then
  mkdir -p reference/objectives
  cp "$SRC"/reference/objectives/*.md reference/objectives/ 2>/dev/null || true
  echo "✓ objective packs em reference/objectives/ (built-in: performance, security, maintainability, …) — para /objective-to-sdd"
fi
echo "Pronto. Reinicie o agente para carregar os comandos."
