<#
  SDD framework installer (Windows) — materializa a fonte neutra framework\ no layout da ferramenta.
  Uso:  .\install.ps1 -Tool claude|windsurf|cursor|opencode|copilot|cline|roo|kilo|aider  [-Dest <dir>]
#>
param(
  [Parameter(Mandatory=$true)][ValidateSet('claude','windsurf','cursor','opencode','copilot','cline','roo','kilo','aider')][string]$Tool,
  [string]$Dest = "."
)
$ErrorActionPreference = 'Stop'
$Src = Join-Path $PSScriptRoot 'framework'
$Skills = Join-Path $PSScriptRoot 'skills'
if (-not (Test-Path (Join-Path $Src 'commands'))) { throw "fonte neutra não encontrada em $Src" }
$Dest = (Resolve-Path $Dest).Path
$Root = (Resolve-Path $PSScriptRoot).Path
if ($Dest -ne $Root) {
  foreach ($f in @('AGENTS.md','EVIDENCE.md')) {
    $srcFile = Join-Path $Root $f; $dstFile = Join-Path $Dest $f
    if ((Test-Path $srcFile) -and -not (Test-Path $dstFile)) { Copy-Item $srcFile $dstFile -Force }
  }
  foreach ($d in @('skills','reference','shared')) {
    $srcDir = Join-Path $Root $d; $dstDir = Join-Path $Dest $d
    if ((Test-Path $srcDir) -and -not (Test-Path $dstDir)) { Copy-Item $srcDir $dstDir -Recurse -Force }
  }
}

function Strip-FrontMatter([string]$path) {
  $lines = Get-Content -LiteralPath $path
  $c = 0; $body = @(); $inBody = $false
  foreach ($l in $lines) {
    if ($inBody) { $body += $l; continue }
    if ($l -match '^---\s*$') { $c++; if ($c -eq 2) { $inBody = $true } }
  }
  ,$body
}
function Sub-Paths([string]$text,[string]$cmd,[string]$rul,[string]$scripts,[string]$base) {
  $text.Replace('.windsurf/workflows',$cmd).Replace('.windsurf/rules',$rul).
        Replace('.windsurf/scripts',$scripts).Replace('.windsurf/',"$base/").Replace('.windsurf',$base)
}
# grava UTF-8 SEM BOM com fim de linha LF (paridade com install.sh; o -Encoding utf8 do PS 5.1 põe BOM)
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
function Save-Text([string]$path,[string]$text){ [System.IO.File]::WriteAllText($path, ($text -replace "`r`n","`n"), $Utf8NoBom) }
function Save-Lines([string]$path,[string[]]$lines){ [System.IO.File]::WriteAllText($path, (($lines -join "`n") + "`n"), $Utf8NoBom) }

switch ($Tool) {
  'windsurf' {
    $cmd = Join-Path $Dest '.windsurf\workflows'; $rul = Join-Path $Dest '.windsurf\rules'
    New-Item -ItemType Directory -Force -Path $cmd,$rul,(Join-Path $Dest '.windsurf\scripts') | Out-Null
    Copy-Item "$Src\commands\*.md" $cmd -Force
    Copy-Item "$Src\rules\*.md" $rul -Force
    Copy-Item "$Src\scripts\*" (Join-Path $Dest '.windsurf\scripts') -Force -ErrorAction SilentlyContinue
    Write-Host "✓ instalado em .windsurf\ (workflows + rules + scripts)"
  }
  'cursor' {
    $cmd = Join-Path $Dest '.cursor\commands'; $rul = Join-Path $Dest '.cursor\rules'; $scr = Join-Path $Dest '.cursor\scripts'
    New-Item -ItemType Directory -Force -Path $cmd,$rul,$scr | Out-Null
    Get-ChildItem "$Src\commands\*.md" | ForEach-Object {
      Save-Text (Join-Path $cmd $_.Name) (Sub-Paths (Get-Content -Raw $_.FullName) '.cursor/commands' '.cursor/rules' '.cursor/scripts' '.cursor')
    }
    Get-ChildItem "$Src\rules\*.md" | ForEach-Object {
      $desc = (Get-Content $_.FullName | Select-String '^description:' | Select-Object -First 1).Line
      $out = @('---','alwaysApply: true') + @($desc | Where-Object {$_}) + @('---') + (Strip-FrontMatter $_.FullName)
      Save-Lines (Join-Path $rul ($_.BaseName + '.mdc')) $out
    }
    Copy-Item "$Src\scripts\*" $scr -Force -ErrorAction SilentlyContinue
    Write-Host "✓ instalado em .cursor\ (commands + rules\*.mdc + scripts)"
  }
  'claude' {
    $cmd = Join-Path $Dest '.claude\commands'; $scr = Join-Path $Dest '.claude\scripts'
    New-Item -ItemType Directory -Force -Path $cmd,$scr | Out-Null
    Get-ChildItem "$Src\commands\*.md" | ForEach-Object {
      Save-Text (Join-Path $cmd $_.Name) (Sub-Paths (Get-Content -Raw $_.FullName) '.claude/commands' 'CLAUDE.md' '.claude/scripts' '.claude')
    }
    Copy-Item "$Src\scripts\*" $scr -Force -ErrorAction SilentlyContinue
    $claudeMd = @('# Regras do projeto — SDD','',
      '> Gerado por install.ps1 a partir de framework\rules\. Sempre em contexto (equivalente ao trigger: always_on).','')
    Get-ChildItem "$Src\rules\*.md" | ForEach-Object { $claudeMd += ''; $claudeMd += (Strip-FrontMatter $_.FullName); $claudeMd += '' }
    Save-Lines (Join-Path $Dest 'CLAUDE.md') $claudeMd
    # camada de hooks pre/post (Python, sem speclok) — só o Claude Code tem settings.json hooks
    $sdd = Join-Path $Dest '.sdd\hooks'
    New-Item -ItemType Directory -Force -Path $sdd | Out-Null
    Copy-Item "$Src\hooks\*.py" $sdd -Force
    $cfg = Join-Path $Dest '.sdd\config.yaml'
    if (-not (Test-Path $cfg)) { Copy-Item "$Src\hooks\sdd.config.example.yaml" $cfg -Force }
    $ct = Join-Path $Dest '.sdd\current-task'; if (-not (Test-Path $ct)) { Save-Text $ct '' }
    $settings = Join-Path $Dest '.claude\settings.json'; $hnote = ''
    if (Test-Path $settings) { $settings = Join-Path $Dest '.claude\settings.sdd.json'; $hnote = ' (settings.json já existe → gravei settings.sdd.json, faça merge do bloco hooks)' }
    $json = @'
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
'@
    Save-Text $settings $json
    Write-Host "✓ instalado: .claude\commands\ + CLAUDE.md + hooks pre/post em .sdd\hooks\ + settings$hnote"
  }
  'opencode' {
    $cmd = Join-Path $Dest '.opencode\commands'; $scr = Join-Path $Dest '.opencode\scripts'
    New-Item -ItemType Directory -Force -Path $cmd,$scr | Out-Null
    Get-ChildItem "$Src\commands\*.md" | ForEach-Object {
      Save-Text (Join-Path $cmd $_.Name) (Sub-Paths (Get-Content -Raw $_.FullName) '.opencode/commands' 'AGENTS.md' '.opencode/scripts' '.opencode')
    }
    Copy-Item "$Src\scripts\*" $scr -Force -ErrorAction SilentlyContinue
    # skills -> .opencode\skills\ (descoberta nativa de skills do OpenCode)
    if (Test-Path $Skills) {
      $sk = Join-Path $Dest '.opencode\skills'
      New-Item -ItemType Directory -Force -Path $sk | Out-Null
      Copy-Item "$Skills\*" $sk -Recurse -Force
    }
    # regras always-on -> AGENTS.md (instruções nativas do OpenCode), bloco gerido idempotente
    $mark = '<!-- SDD-RULES (gerado pelo install — não edite à mão) -->'
    $agents = Join-Path $Dest 'AGENTS.md'
    $pre = @()
    if (Test-Path $agents) {
      foreach ($l in Get-Content -LiteralPath $agents) { if ($l.Contains($mark)) { break }; $pre += $l }
    }
    $out = $pre + @($mark,'','## SDD — regras always-on')
    Get-ChildItem "$Src\rules\*.md" | ForEach-Object { $out += ''; $out += (Strip-FrontMatter $_.FullName); $out += '' }
    Save-Lines $agents $out
    Write-Host "✓ instalado: .opencode\commands\ + .opencode\scripts\ + .opencode\skills\ + regras no AGENTS.md (bloco gerido)"
  }
  'copilot' {
    $prm = Join-Path $Dest '.github\prompts'; $scr = Join-Path $Dest '.github\scripts'
    New-Item -ItemType Directory -Force -Path $prm,$scr | Out-Null
    Get-ChildItem "$Src\commands\*.md" | ForEach-Object {
      Save-Text (Join-Path $prm ($_.BaseName + '.prompt.md')) (Sub-Paths (Get-Content -Raw $_.FullName) '.github/prompts' '.github/copilot-instructions.md' '.github/scripts' '.github')
    }
    Copy-Item "$Src\scripts\*" $scr -Force -ErrorAction SilentlyContinue
    $ci = @('# Instruções do projeto — SDD','','> Gerado por install.ps1 a partir de framework\rules\. Sempre em contexto.')
    Get-ChildItem "$Src\rules\*.md" | ForEach-Object { $ci += ''; $ci += (Strip-FrontMatter $_.FullName); $ci += '' }
    Save-Lines (Join-Path $Dest '.github\copilot-instructions.md') $ci
    Write-Host "✓ instalado: .github\prompts\*.prompt.md + .github\copilot-instructions.md + .github\scripts\"
  }
  'cline' {
    $cmd = Join-Path $Dest '.clinerules\workflows'; $rul = Join-Path $Dest '.clinerules'; $scr = Join-Path $Dest '.clinerules\scripts'
    New-Item -ItemType Directory -Force -Path $cmd,$scr | Out-Null
    Get-ChildItem "$Src\commands\*.md" | ForEach-Object {
      Save-Text (Join-Path $cmd $_.Name) (Sub-Paths (Get-Content -Raw $_.FullName) '.clinerules/workflows' '.clinerules' '.clinerules/scripts' '.clinerules')
    }
    Get-ChildItem "$Src\rules\*.md" | ForEach-Object { Save-Lines (Join-Path $rul $_.Name) (Strip-FrontMatter $_.FullName) }
    Copy-Item "$Src\scripts\*" $scr -Force -ErrorAction SilentlyContinue
    Write-Host "✓ instalado: .clinerules\workflows\ + .clinerules\*.md (rules) + .clinerules\scripts\"
  }
  'roo' {
    $cmd = Join-Path $Dest '.roo\commands'; $rul = Join-Path $Dest '.roo\rules'; $scr = Join-Path $Dest '.roo\scripts'
    New-Item -ItemType Directory -Force -Path $cmd,$rul,$scr | Out-Null
    Get-ChildItem "$Src\commands\*.md" | ForEach-Object {
      Save-Text (Join-Path $cmd $_.Name) (Sub-Paths (Get-Content -Raw $_.FullName) '.roo/commands' '.roo/rules' '.roo/scripts' '.roo')
    }
    Get-ChildItem "$Src\rules\*.md" | ForEach-Object { Save-Lines (Join-Path $rul $_.Name) (Strip-FrontMatter $_.FullName) }
    Copy-Item "$Src\scripts\*" $scr -Force -ErrorAction SilentlyContinue
    Write-Host "✓ instalado: .roo\commands\ + .roo\rules\ + .roo\scripts\"
  }
  'kilo' {
    $cmd = Join-Path $Dest '.kilo\commands'; $rul = Join-Path $Dest '.kilo\rules'; $scr = Join-Path $Dest '.kilo\scripts'
    New-Item -ItemType Directory -Force -Path $cmd,$rul,$scr | Out-Null
    Get-ChildItem "$Src\commands\*.md" | ForEach-Object {
      Save-Text (Join-Path $cmd $_.Name) (Sub-Paths (Get-Content -Raw $_.FullName) '.kilo/commands' '.kilo/rules' '.kilo/scripts' '.kilo')
    }
    Get-ChildItem "$Src\rules\*.md" | ForEach-Object { Save-Lines (Join-Path $rul $_.Name) (Strip-FrontMatter $_.FullName) }
    Copy-Item "$Src\scripts\*" $scr -Force -ErrorAction SilentlyContinue
    # skills -> .kilo\skills\ (descoberta nativa de skills do Kilo; mesmas skills do OpenCode)
    if (Test-Path $Skills) {
      $sk = Join-Path $Dest '.kilo\skills'
      New-Item -ItemType Directory -Force -Path $sk | Out-Null
      Copy-Item "$Skills\*" $sk -Recurse -Force
    }
    Write-Host "✓ instalado: .kilo\commands\ + .kilo\rules\ + .kilo\scripts\ + .kilo\skills\"
  }
  'aider' {
    $cmd = Join-Path $Dest '.aider\commands'; $scr = Join-Path $Dest '.aider\scripts'
    New-Item -ItemType Directory -Force -Path $cmd,$scr | Out-Null
    Get-ChildItem "$Src\commands\*.md" | ForEach-Object {
      Save-Text (Join-Path $cmd $_.Name) (Sub-Paths (Get-Content -Raw $_.FullName) '.aider/commands' 'CONVENTIONS.md' '.aider/scripts' '.aider')
    }
    Copy-Item "$Src\scripts\*" $scr -Force -ErrorAction SilentlyContinue
    $conv = @('# CONVENTIONS — SDD','',
      '> Gerado por install.ps1 a partir de framework\rules\. Carregue com: aider --read CONVENTIONS.md',
      '> (ou adicione `read: CONVENTIONS.md` ao .aider.conf.yml). Comandos-prompt em .aider\commands\ (use /read).')
    Get-ChildItem "$Src\rules\*.md" | ForEach-Object { $conv += ''; $conv += (Strip-FrontMatter $_.FullName); $conv += '' }
    Save-Lines (Join-Path $Dest 'CONVENTIONS.md') $conv
    Write-Host "✓ instalado: CONVENTIONS.md (rules) + .aider\commands\ (prompts p/ /read) + .aider\scripts\"
    Write-Host "  ↳ Aider não tem slash-command custom: adicione 'read: CONVENTIONS.md' ao .aider.conf.yml"
  }
}
# objective packs (goal-driven) — tool-agnostic: vão pra reference/objectives/ no projeto.
# São os pacotes de diagnóstico built-in que /objective-to-sdd consome (já vêm prontos).
$objSrc = Join-Path $Src 'reference\objectives'
if (Test-Path $objSrc) {
  $objDest = Join-Path $Dest 'reference\objectives'
  New-Item -ItemType Directory -Force -Path $objDest | Out-Null
  Copy-Item "$objSrc\*.md" $objDest -Force
  Write-Host "✓ objective packs em reference\objectives\ (built-in: performance, security, maintainability, …) — para /objective-to-sdd"
}
Write-Host "Pronto. Reinicie o agente para carregar os comandos."

