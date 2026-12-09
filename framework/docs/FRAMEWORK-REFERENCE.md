# Sistema SDD (Spec-Driven Development) - Documentação Completa

## Índice

1. [Visão Geral](#visão-geral)
2. [Estrutura do Sistema](#estrutura-do-sistema)
3. [Rules (Governança)](#rules-governança)
4. [Scripts](#scripts)
5. [Hooks (pre/post)](#hooks-prepost--só-claude-code)
6. [Bootstrap Workflows](#bootstrap-workflows)
6. [Roadmap Pipeline](#roadmap-pipeline)
7. [Validation Workflows](#validation-workflows)
8. [Artifacts SDD](#artifacts-sdd)
9. [Fluxo de Trabalho](#fluxo-de-trabalho)
10. [Guia Rápido](#guia-rápido)

---

## Visão Geral

O SDD é um framework de governança de desenvolvimento que impõe disciplina através de especificações formais antes da implementação. A **fonte de verdade** é o diretório `framework/`, que consiste em:

- **27 Commands** (workflows que viram `/comandos`): 11 Bootstrap, 4 Roadmap, 8 Validation, 4 Utility (`sdd` conductor, `ticket-to-sdd`, `compare-spec-vs-implementation`, `generate-enforcement`)
- **2 Rules** (sempre ativos): Governança aplicada em toda interação
- **2 Hooks** pre/post em Python (só Claude Code): `scope_guard` (PreToolUse) + `compile_check` (PostToolUse) — gates determinísticos
- **1 Script** (3 variantes: `.sh` / `.ps1` / `.bat`): Detecção de trabalho paralelo

**Total: 27 workflows.** A fonte de verdade dos slash commands é `framework/commands/`; se esta contagem divergir dos arquivos, confie nos arquivos.

### Como é instalado (multi-ferramenta)

`framework/` é **neutro**. Um instalador materializa o layout que cada ferramenta entende — você **não** edita as pastas geradas, edita `framework/` e re-roda o instalador:

```bash
bash install.sh --claude      # ou: windsurf · cursor · opencode · copilot · cline · roo · aider
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Tool claude   # Windows
```

Cada comando vira `/nome` (ex.: `framework/commands/sdd.md` → `/sdd`). Depois de instalar, **reinicie a ferramenta** e rode `/sdd`. Passo a passo para iniciantes em `QUICK-START.md`; mapeamento por ferramenta (e os hooks) em `../README.md`.

> **Padrão de referência central:** `reference/` guarda o "golden standard" da organização. `/build-reference-standard` popula; `/audit-against-standard` audita um projeto contra ele, lista os desvios e gera o spec/plan/tasks de conformação (parando antes de implementar).
>
> **Objetivos (goal-driven):** `reference/objectives/` traz pacotes de diagnóstico (performance, security, reliability, cost, dependencies, observability, maintainability, accessibility — extensível). `/objective-to-sdd` recebe um objetivo difuso ("está lento", "atualizar as libs"), diagnostica o código, e gera o spec/plan/tasks de remediação. Ver `reference/README.md` e `reference/objectives/README.md`.

### Princípio Fundamental

**Codebase é source of truth, não o ticket.**

Toda especificação é baseada em análise de código existente, não em suposições ou texto de ticket.

---

## O que Cada Parte Faz? (Explicação Simples)

### Analogia: Construindo uma Casa

Imagine que desenvolver software é como construir uma casa. O SDD funciona assim:

**1. Rules (Regras de Segurança)**
- Como um fiscal de obras que está sempre presente
- Impede você de fazer coisas perigosas (ex: demolir uma parede sem verificar se é estrutural)
- Garante que você siga as normas de construção

**2. Bootstrap (Levantamento Inicial)**
- Como um arquiteto que visita o terreno antes de projetar
- Analisa o que já existe (fundação, estruturas, padrões usados)
- Documenta tudo para referência futura
- **Faz uma vez só** (ou quando o terreno muda muito)

**3. Roadmap Pipeline (Processo de Construção)**
- Como seguir um plano de construção em etapas:
  - **Spec**: Desenho arquitetônico (o que construir e por quê)
  - **Plan**: Plano de execução (como construir, em que ordem)
  - **Tasks**: Lista de tarefas (pintar parede 1, instalar janela 2, etc.)
  - **Implement**: Construção real (você com martelo e pregos)

**4. Validation (Inspeção de Qualidade)**
- Como um inspetor que verifica se está tudo certo
- Valida antes, durante e depois da construção
- Garante que segue os padrões e não tem defeitos

**5. Artifacts (Documentação)**
- Como plantas, manuais e registros da construção
- Ficam guardados para consulta futura
- Ajudam novos trabalhadores a entender o projeto

### O que Cada Componente Faz na Prática

#### Rules (2 arquivos - Sempre Ativos)

**checkpoint-discipline.md**
- **O que faz:** Para você em 5 momentos críticos para confirmar se pode prosseguir
- **Por que existe:** Prevenir erros caros (deletar arquivo errado, modificar área sensível sem aprovação)
- **Exemplo:** Você vai modificar um arquivo de auditoria → Sistema para e pede confirmação

**sdd-principles.md**
- **O que faz:** Define 10 regras que você deve sempre seguir
- **Por que existe:** Garantir consistência (todos seguem as mesmas regras)
- **Exemplo:** "Spec before code" = Nunca comece a codificar sem ter uma especificação

#### Script (1 arquivo)

**scan-neighbors.sh**
- **O que faz:** Procura outros desenvolvedores trabalhando em coisas parecidas
- **Por que existe:** Prevenir que 2 pessoas façam o mesmo trabalho ou entrem em conflito
- **Exemplo:** Você vai criar uma feature de "cancelamento" → Script avisa que João já está trabalhando nisso

#### Bootstrap Workflows (8 workflows - Executar Uma Vez)

**bootstrap-constitution**
- **O que faz:** Cria o documento de princípios do projeto
- **Por que existe:** Definir as regras do jogo antes de começar
- **Exemplo:** "Toda entidade segue o padrão canônico do projeto", "Auditoria em operações de escrita"

**bootstrap-brownfield**
- **O que faz:** Analisa TODO o código existente e gera 3 documentos:
  - pattern-catalog.md: Padrões que o código já usa
  - glossary.md: Termos de domínio (ex: os termos canônicos do domínio do projeto)
  - protected-areas.md: Arquivos sensíveis que precisam cuidado extra
- **Por que existe:** Entender o que já existe antes de adicionar coisas novas
- **Exemplo:** Descobre que 95% das entidades seguem o padrão canônico de persistência → Novo código deve seguir isso

**bootstrap-coding-conventions**
- **O que faz:** Documenta convenções de código (como tratar erros, segurança, etc.)
- **Por que existe:** Padronizar estilo de código
- **Exemplo:** "Sempre logar exceções com context", "Validar autorização em todo endpoint"

**bootstrap-glossary**
- **O que faz:** Atualiza só o glossário (vocabulário)
- **Por que existe:** Manter termos atualizados sem re-executar tudo
- **Exemplo:** Adicionar novo termo de domínio ao glossário

**bootstrap-select-examples**
- **O que faz:** Seleciona exemplos de código bom para cada padrão
- **Por que existe:** Ter referência de como fazer certo
- **Exemplo:** ExampleEntity.ext é o exemplo canônico de entidade seguindo o padrão canônico do projeto

**bootstrap-generate-examples**
- **O que faz:** Gera exemplos de código quando não existe exemplo real
- **Por que existe:** Ter referência mesmo quando padrão é novo
- **Exemplo:** Gera exemplo de como usar novo pattern de cache

**bootstrap-multi-project**
- **O que faz:** Executa bootstrap em todos os projetos do workspace de uma vez
- **Por que existe:** Economizar tempo em ambiente multi-projeto
- **Exemplo:** Bootstrap em todos os microservices do workspace

**auto-sdd-bootstrap**
- **O que faz:** Bootstrap completo + criação de spec automática
- **Por que existe:** Acelerar início de projeto
- **Exemplo:** Recebe ticket, faz bootstrap, gera spec inicial

#### Roadmap Pipeline (4 workflows + 1 validação - Por Feature)

**validate-ticket-quality**
- **O que faz:** Analisa o ticket e dá uma nota (0-100)
- **Por que existe:** Garantir que ticket tem informação suficiente
- **Exemplo:** Ticket vago "Implementar feature X" → Score 30 → Retornar para clarificação

**roadmap-create-spec**
- **O que faz:** Cria especificação técnica analisando o CÓDIGO (não o ticket)
- **Por que existe:** Especificação baseada em realidade, não em suposições
- **Processo:**
  1. Lê o ticket
  2. Analisa código relacionado (entidades, services, controllers)
  3. Compara com features similares
  4. Identifica exatamente o que falta
  5. Detecta se outros devs estão trabalhando em algo parecido
  6. Gera spec.md
- **Exemplo:** Ticket diz "criar schema" → Código mostra que schema existe, só falta a configuração canônica → Spec diz "aplicar o padrão canônico de persistência"

**roadmap-plan**
- **O que faz:** Transforma spec em plano técnico (como implementar)
- **Por que existe:** Planejar antes de codificar evita retrabalho
- **Processo:**
  1. Lê spec
  2. Identifica arquivos a modificar
  3. Define fases (grupos de 1-3 arquivos)
  4. Define steps concretos (arquivo X, linha Y, adicionar Z)
  5. Identifica riscos
- **Exemplo:** Spec diz "aplicar o padrão canônico de persistência" → Plan diz "Fase 1: Modificar ExampleEntity.ext linha 24, seguindo o padrão canônico do projeto (ex.: ExampleEntity.ext:24-53)"

**roadmap-tasks**
- **O que faz:** Decompõe plan em tasks pequenas e verificáveis
- **Por que existe:** Tasks pequenas são mais fáceis de implementar e revisar
- **Processo:**
  1. Lê plan
  2. Cria 1 task por arquivo (preferido)
  3. Define dependências entre tasks
  4. Define critérios de "pronto" para cada task
- **Exemplo:** Task 1: "Adicionar o import necessário ao padrão canônico em ExampleEntity.ext" (Done: import presente na linha 8)

**roadmap-implement**
- **O que faz:** Implementa tasks uma por vez
- **Por que existe:** Implementação disciplinada, verificada passo a passo
- **Processo:**
  1. Escolhe próxima task (com dependências completas)
  2. Lê exemplo canônico
  3. Verifica se arquivo é área protegida (se sim, pede aprovação)
  4. Implementa exatamente como task especifica
  5. Verifica critérios de "pronto"
  6. Marca task como completa
  7. Repete para próxima task
  8. Após todas: verifica se outros devs criaram conflitos
- **Exemplo:** Implementa Task 1 (adicionar import) → Verifica que import está lá → Marca completa → Passa para Task 2

#### Validation Workflows (6 workflows - Validações)

**spec-delta-markers**
- **O que faz:** Verifica se spec marca claramente o que é ADDED/MODIFIED/REMOVED
- **Por que existe:** Spec deve deixar claro o que muda
- **Exemplo:** Spec sem marcações → Delta ratio 30% → Falha → Adicionar marcações

**validate-spec-size**
- **O que faz:** Verifica se spec não está muito grande
- **Por que existe:** Specs grandes indicam que feature deve ser dividida
- **Exemplo:** Spec com 15 deliverables → Recomenda split em 2 specs

**compare-spec-vs-implementation**
- **O que faz:** Compara o que spec pediu vs o que foi implementado
- **Por que existe:** Garantir que implementação segue spec
- **Exemplo:** Spec pede modificar 3 arquivos → Implementação modificou 5 → Alerta

**validate-implementation**
- **O que faz:** Valida se código segue patterns, constitution e protected-areas
- **Por que existe:** Garantir compliance e qualidade
- **Exemplo:** Código não segue o padrão canônico do projeto → Viola pattern-catalog → Falha

**ticket-to-sdd**
- **O que faz:** Bootstrap rápido a partir de ticket JSON
- **Por que existe:** Acelerar início quando ticket é bom
- **Exemplo:** Ticket JSON completo → Gera estrutura SDD + spec inicial

#### Artifacts (Documentos Gerados)

**Artifacts Base** (gerados por bootstrap)

**constitution.md**
- **O que é:** Documento de princípios do projeto
- **Contém:** Domain hint, compliance profile, non-negotiables
- **Exemplo:** "Autorização obrigatória em endpoints", "Toda entidade segue o padrão canônico do projeto"

**pattern-catalog.md**
- **O que é:** Catálogo de padrões de código
- **Contém:** Patterns em 6 categorias, exemplos canônicos, thresholds
- **Exemplo:** "DAT-01: Entidade seguindo o padrão canônico de persistência - 95% adoption - Exemplo: ExampleEntity.ext:24-85"

**glossary.md**
- **O que é:** Dicionário de termos do domínio
- **Contém:** Termos canônicos, definições, sinônimos, relacionamentos
- **Exemplo:** "TermoCanônico: definição do conceito de domínio. Sinônimo: TermoLegado (deprecated). Relaciona-se com: outros termos do domínio"

**protected-areas.md**
- **O que é:** Lista de arquivos sensíveis
- **Contém:** File paths, categorias, policy tiers
- **Exemplo:** "AuditLogWriter.java - Categoria: Compliance & Audit - Policy: RESTRICTED - Requer aprovação de compliance"

**Artifacts Feature** (gerados por roadmap)

**spec.md**
- **O que é:** Especificação da feature
- **Contém:** Problem statement, deliverables, acceptance criteria
- **Exemplo:** "Aplicar o padrão canônico de persistência em ExampleEntity.ext para integrar com a camada de dados existente"

**plan.md**
- **O que é:** Plano técnico de implementação
- **Contém:** Fases, steps, protected areas impact, risk assessment
- **Exemplo:** "Fase 1: Modificar ExampleEntity.ext - Step 1: Adicionar import linha 8 - Step 2: Aplicar o padrão canônico linha 24"

**tasks.md**
- **O que é:** Lista de tasks atômicas
- **Contém:** Tasks, dependencies, done criteria
- **Exemplo:** "Task 1: Adicionar import - Status: Pending - Done: import presente em linha 8"

### Resumo: Quando Usar Cada Parte

**Uma vez (Setup):**
- bootstrap-constitution → Define princípios
- bootstrap-brownfield → Analisa código existente
- bootstrap-select-examples → Seleciona exemplos

**Por feature (Sempre):**
- validate-ticket-quality → Valida ticket
- roadmap-create-spec → Cria spec
- spec-delta-markers → Valida spec
- roadmap-plan → Cria plan
- roadmap-tasks → Cria tasks
- roadmap-implement → Implementa
- validate-implementation → Valida código

**Durante desenvolvimento (Automático):**
- Rules → Aplicados sempre
- scan-neighbors.sh → Executado em 2 pontos (spec e implementação)

---

## O que Cada Arquivo .md Faz?

### Arquivos em framework/rules/ (Governança)

**checkpoint-discipline.md**
- **O que é:** Documento que define os 5 checkpoints obrigatórios e 3 soft checkpoints
- **O que contém:**
  - Checkpoint 1: Protected Areas (antes de modificar arquivo sensível)
  - Checkpoint 2: Destructive Operations (antes de deletar/modificar irreversivelmente)
  - Checkpoint 3: SDD Artifact Conflict (quando documentos conflitam)
  - Checkpoint 4: Underspecified Spec (quando spec não responde pergunta)
  - Checkpoint 5: Between SDD Phases (entre spec → plan → tasks → implement)
  - Soft Checkpoint A: Pattern deviation
  - Soft Checkpoint B: New glossary term
  - Soft Checkpoint C: Threshold downgrade
  - Anti-patterns (erros comuns a evitar)
  - Como apresentar um checkpoint
- **Quando é usado:** Sempre (trigger: always_on) - consultado em toda interação
- **Quem usa:** Sistema SDD automaticamente
- **Exemplo prático:** Você vai modificar `AuditLogWriter.java` → Sistema lê este arquivo → Identifica que é Checkpoint 1 → Para e pede confirmação

**sdd-principles.md**
- **O que é:** Documento que define os 10 princípios binding do SDD
- **O que contém:**
  - Principle 1: Spec before code
  - Principle 2: Plan before implementation
  - Principle 3: Constitution is authoritative
  - Principle 4: Glossary is vocabulary
  - Principle 5: Pattern catalog is convention
  - Principle 6: Protected areas have policies
  - Principle 7: Tests are part of change
  - Principle 8: Honest uncertainty
  - Principle 9: Reversibility bias
  - Principle 10: Scope discipline
  - Ordem de resolução de conflitos
- **Quando é usado:** Sempre (trigger: always_on) - consultado em toda interação
- **Quem usa:** Sistema SDD automaticamente
- **Exemplo prático:** Você tenta implementar sem spec → Sistema lê este arquivo → Identifica violação do Principle 1 → Bloqueia

### Arquivos em framework/commands/ (Workflows)

**bootstrap-constitution.md**
- **O que é:** Workflow que cria o documento de princípios do projeto
- **O que contém:**
  - Instruções passo a passo para criar constitution.md
  - Perguntas de elicitação (domain hint, compliance profile, non-negotiables)
  - Template de constitution.md
  - Critérios de aceitação
- **Quando é usado:** Primeira vez no projeto, antes de qualquer outro bootstrap
- **Quem usa:** Desenvolvedor executa `/bootstrap-constitution`
- **Produz:** `docs/sdd/constitution.md`
- **Exemplo prático:** Novo projeto → Executa workflow → Responde perguntas → Gera constitution.md com "Domain: {domain}, Compliance: {compliance-profile}, Non-negotiable: autorização obrigatória"

**bootstrap-brownfield.md**
- **O que é:** Workflow mais pesado que analisa codebase existente e gera 3 artifacts base
- **O que contém:**
  - Instruções para executar 3 skills em sequência
  - Skill 1: analyze-codebase-patterns → pattern-catalog.md
  - Skill 2: extract-domain-terms → glossary.md
  - Skill 3: detect-protected-areas → protected-areas.md
  - Cross-validation entre artifacts
  - Geração de bootstrap-report.md
  - Critérios de aceitação
- **Quando é usado:** Primeira vez em codebase existente, após constitution.md criado
- **Quem usa:** Desenvolvedor executa `/bootstrap-brownfield`
- **Produz:** pattern-catalog.md, glossary.md, protected-areas.md, bootstrap-report.md
- **Tempo:** 2-4 horas
- **Exemplo prático:** Codebase com 500 arquivos → Workflow analisa tudo → Encontra 25 patterns, 150 termos, 45 áreas protegidas → Gera 3 documentos

**bootstrap-coding-conventions.md**
- **O que é:** Workflow que extrai e documenta convenções de código
- **O que contém:**
  - Instruções para analisar codebase
  - Foco em security, error handling, compliance
  - Template de coding-conventions.md
- **Quando é usado:** Após bootstrap-brownfield, quando precisar documentar convenções
- **Quem usa:** Desenvolvedor executa `/bootstrap-coding-conventions`
- **Produz:** `docs/sdd/coding-conventions.md`
- **Exemplo prático:** Analisa código → Identifica "Sempre logar exceções com o context de autorização" → Documenta em coding-conventions.md

**bootstrap-glossary.md**
- **O que é:** Workflow que atualiza glossário isoladamente
- **O que contém:**
  - Instruções para executar skill extract-domain-terms
  - Review e escrita de glossary.md
- **Quando é usado:** Quando precisar atualizar glossário sem re-executar bootstrap completo
- **Quem usa:** Desenvolvedor executa `/bootstrap-glossary`
- **Produz:** `docs/sdd/glossary.md` (atualizado)
- **Exemplo prático:** Novo termo de domínio surgiu → Executa workflow → Adiciona ao glossário

**bootstrap-select-examples.md**
- **O que é:** Workflow que seleciona exemplos canônicos do código existente
- **O que contém:**
  - Instruções para ler pattern-catalog.md
  - Para cada pattern, encontrar exemplo completo no código
  - Copiar exemplo para docs/sdd/examples/
  - Anotar exemplo com explicações
- **Quando é usado:** Após bootstrap-brownfield
- **Quem usa:** Desenvolvedor executa `/bootstrap-select-examples`
- **Produz:** `docs/sdd/examples/` (arquivos anotados)
- **Exemplo prático:** Pattern "Entidade com o padrão canônico de persistência" → Encontra ExampleEntity.ext → Copia para examples/ → Anota linhas importantes

**bootstrap-generate-examples.md**
- **O que é:** Workflow que gera exemplos de código quando não existe exemplo real
- **O que contém:**
  - Instruções para ler pattern-catalog.md
  - Para patterns sem exemplo, gerar código de referência
  - Salvar em docs/sdd/examples/generated/
  - Marcar claramente como "NÃO PARA PRODUÇÃO"
- **Quando é usado:** Quando patterns não têm exemplos canônicos no codebase
- **Quem usa:** Desenvolvedor executa `/bootstrap-generate-examples`
- **Produz:** `docs/sdd/examples/generated/` (código gerado)
- **Exemplo prático:** Pattern novo de cache sem exemplo → Gera exemplo sintético → Salva em generated/

**bootstrap-multi-project.md**
- **O que é:** Workflow que executa bootstrap em todos os projetos do workspace de uma vez
- **O que contém:**
  - Lista dos projetos descobertos no workspace
  - Instruções para executar bootstrap-brownfield em cada um
  - Consolidação de resultados
- **Quando é usado:** Ambiente multi-projeto
- **Quem usa:** Desenvolvedor executa `/bootstrap-multi-project`
- **Produz:** Artifacts SDD em cada projeto
- **Exemplo prático:** Vários microservices → Executa em todos → Gera pattern-catalog.md em cada um

**auto-sdd-bootstrap.md**
- **O que é:** Workflow que faz bootstrap completo + criação de spec automática
- **O que contém:**
  - Instruções para executar bootstrap-brownfield
  - Criação de spec a partir de ticket
  - Tudo em um workflow
- **Quando é usado:** Início rápido de projeto com ticket
- **Quem usa:** Desenvolvedor executa `/auto-sdd-bootstrap`
- **Produz:** Artifacts base + spec.md
- **Exemplo prático:** Ticket JSON → Executa workflow → Gera constitution, pattern-catalog, glossary, protected-areas, spec.md

**validate-ticket-quality.md**
- **O que é:** Workflow que valida qualidade do ticket
- **O que contém:**
  - Instruções para analisar campos do ticket
  - Critérios de avaliação (título, descrição, ACs, prioridade, dependências)
  - Cálculo de score (0-100)
  - Identificação de gaps e ambiguidades
  - Geração de report
- **Quando é usado:** Antes de criar spec (primeiro passo do roadmap)
- **Quem usa:** Desenvolvedor executa `/validate-ticket-quality`
- **Produz:** Report com score, gaps, ambiguidades
- **Score mínimo:** 60
- **Exemplo prático:** Ticket "Implementar feature X" → Analisa → Score 30 → Report: "Falta descrição, ACs, prioridade" → Retornar ticket

**roadmap-create-spec.md**
- **O que é:** Workflow que cria especificação técnica analisando código
- **O que contém:**
  - 11 steps detalhados:
    - Step 1: Load SDD artifacts
    - Step 2: Code analysis (entidades, services, controllers, repos, DTOs, tests, migrations)
    - Step 2.5: Disambiguation (resolver termos ambíguos)
    - Step 3: Pattern comparison (comparar com features similares)
    - Step 3.5: Canonical diff (comparar linha-a-linha)
    - Step 4: Cross-validation
    - Step 4.5: Inverse verification (buscar evidência contrária)
    - Step 4.7: Scan neighbors (detectar branches paralelas)
    - Step 5: Generate spec.md
    - Step 6: Self-validation
    - Step 7: Present for review
  - Anti-patterns a evitar (ticket-as-truth, phantom out-of-scope, etc.)
  - Lessons learned (caso PROJ-123)
  - Template de spec.md
- **Quando é usado:** Após ticket validado (score >= 60)
- **Quem usa:** Desenvolvedor executa `/roadmap-create-spec`
- **Produz:** `docs/sdd/specs/{feature-id}/spec.md`
- **Tempo:** 30-60 min
- **Exemplo prático:** Ticket diz "criar schema" → Analisa código → Descobre que schema existe, falta a configuração canônica → Gera spec.md: "Aplicar o padrão canônico de persistência em ExampleEntity.ext"

**roadmap-plan.md**
- **O que é:** Workflow que transforma spec em plano técnico
- **O que contém:**
  - 6 steps detalhados:
    - Step 1: Load context (spec + 4 artifacts base)
    - Step 2: Read canonical examples
    - Step 3: Read target files
    - Step 4: Generate plan.md
    - Step 5: Validate vs spec
    - Step 6: Present for review
  - Template de plan.md
  - Estrutura de phases e steps
- **Quando é usado:** Após spec aceito + delta markers validados
- **Quem usa:** Desenvolvedor executa `/roadmap-plan`
- **Produz:** `docs/sdd/specs/{feature-id}/plan.md`
- **Tempo:** 20-40 min
- **Exemplo prático:** Spec diz "aplicar o padrão canônico de persistência" → Plan diz "Fase 1: Modificar ExampleEntity.ext linha 24, seguindo o padrão canônico do projeto (ex.: ExampleEntity.ext:24-53)"

**roadmap-tasks.md**
- **O que é:** Workflow que decompõe plan em tasks atômicas
- **O que contém:**
  - 5 steps detalhados:
    - Step 1: Load context
    - Step 2: Identify task boundaries (1 arquivo por task preferido)
    - Step 3: Generate tasks.md
    - Step 4: Validate vs plan/spec
    - Step 5: Present for review
  - Template de tasks.md
  - Estrutura de cada task (status, phase, file, depends on, priority, description, steps, done criteria)
- **Quando é usado:** Após plan aceito
- **Quem usa:** Desenvolvedor executa `/roadmap-tasks`
- **Produz:** `docs/sdd/specs/{feature-id}/tasks.md`
- **Tempo:** 15-30 min
- **Exemplo prático:** Plan com 2 fases → Gera 5 tasks → Task 1: "Adicionar import" (Done: import presente linha 8), Task 2: "Aplicar o padrão canônico" (Done: configuração presente linha 24)

**roadmap-implement.md**
- **O que é:** Workflow que implementa tasks uma por vez (ÚNICO que modifica código)
- **O que contém:**
  - 11 steps detalhados por task:
    - Step 1: Load context
    - Step 2: Select next task
    - Step 3: Read canonical example
    - Step 4: Read target file
    - Step 5: Protected area checkpoint (se aplicável)
    - Step 6: Implement task
    - Step 7: Verify done criteria
    - Step 8: Update tasks.md
    - Step 9: Report and continue
    - Step 10: Final validation (após todas tasks)
    - Step 11: Post-impl conflict check (scan-neighbors.sh)
  - Regras de implementação (match canonical, preserve style, use glossary terms, etc.)
  - Template de Implementation Summary
- **Quando é usado:** Após tasks aceitas
- **Quem usa:** Desenvolvedor executa `/roadmap-implement`
- **Produz:** Código modificado + tasks.md atualizado
- **Tempo:** Variável
- **Exemplo prático:** Task 1 "Adicionar import" → Lê ExampleEntity.ext (exemplo canônico) → Adiciona import em ExampleEntity.ext → Verifica que import está lá → Marca task como Completed → Passa para Task 2

**spec-delta-markers.md**
- **O que é:** Workflow que valida uso de delta markers (ADDED/MODIFIED/REMOVED) na spec
- **O que contém:**
  - Instruções para scan da spec
  - Validação vs constitution
  - Validação vs protected-areas
  - Cálculo de delta ratio
  - Geração de report
- **Quando é usado:** Após criar spec, antes de plan
- **Quem usa:** Desenvolvedor executa `/spec-delta-markers`
- **Produz:** Report com delta ratio, violações, recomendações
- **Delta ratio mínimo:** 50%
- **Tempo:** 5-10 min
- **Exemplo prático:** Spec sem marcações → Delta ratio 30% → Report: "Adicionar ADDED/MODIFIED/REMOVED em deliverables"

**validate-spec-size.md**
- **O que é:** Workflow que valida tamanho da spec
- **O que contém:**
  - Instruções para análise de tamanho
  - Contagem de deliverables
  - Contagem de acceptance criteria
  - Avaliação de complexidade
  - Recomendação de split se necessário
- **Quando é usado:** Antes de plan
- **Quem usa:** Desenvolvedor executa `/validate-spec-size`
- **Produz:** Report com tamanho, recomendação de split
- **Critérios:** > 10 deliverables ou > 20 ACs → considerar split
- **Tempo:** 5-10 min
- **Exemplo prático:** Spec com 15 deliverables → Report: "Recomendado split em 2 specs: Feature A (8 deliverables) e Feature B (7 deliverables)"

**compare-spec-vs-implementation.md**
- **O que é:** Workflow que compara spec vs código implementado
- **O que contém:**
  - Instruções para leitura de spec
  - Análise de código modificado
  - Comparação de deliverables
  - Identificação de divergências
  - Geração de report
- **Quando é usado:** Após implementação, antes de code review
- **Quem usa:** Desenvolvedor executa `/compare-spec-vs-implementation`
- **Produz:** Report com divergências, coverage
- **Tempo:** 10-20 min
- **Exemplo prático:** Spec pede 3 arquivos → Implementação modificou 5 → Report: "2 arquivos fora do escopo: X.java, Y.java"

**validate-implementation.md**
- **O que é:** Workflow que valida implementação vs patterns, constitution, protected-areas
- **O que contém:**
  - Instruções para leitura de artifacts
  - Análise de código modificado
  - Validação vs patterns
  - Validação vs constitution
  - Validação vs protected-areas
  - Geração de compliance report
- **Quando é usado:** Após implementação, antes de code review
- **Quem usa:** Desenvolvedor executa `/validate-implementation`
- **Produz:** Compliance report com violações
- **Tempo:** 10-20 min
- **Exemplo prático:** Código não segue o padrão canônico de persistência → Viola pattern-catalog → Report: "Violação: Entity fora do padrão canônico (pattern DAT-01 - 95% adoption)"

**ticket-to-sdd.md**
- **O que é:** Workflow que faz bootstrap rápido a partir de ticket JSON
- **O que contém:**
  - Instruções para parse de ticket JSON
  - Extração de contexto
  - Inicialização de artifacts SDD
  - Criação de spec inicial
- **Quando é usado:** Bootstrap rápido quando ticket é completo
- **Quem usa:** Desenvolvedor executa `/ticket-to-sdd`
- **Produz:** Estrutura docs/sdd/ + spec.md inicial
- **Tempo:** 10-20 min
- **Exemplo prático:** Ticket JSON completo → Parse → Cria estrutura → Gera spec.md inicial

### Arquivos em docs/sdd/ (Artifacts Gerados)

**constitution.md**
- **O que é:** Documento de princípios do projeto
- **O que contém:**
  - Domain hint (ex: "{domain}")
  - Compliance profile (ex: "{compliance-profile}" — calibrar por projeto, ex.: SOC2, ISO 27001, GDPR)
  - Non-negotiables (princípios invioláveis)
  - Entry modules
  - Architectural constraints
- **Gerado por:** `/bootstrap-constitution`
- **Usado por:** Todos os workflows (autoritativo)
- **Exemplo de conteúdo:**
  ```
  Domain: {domain}
  Compliance: {compliance-profile}
  Non-negotiables:
  - Autorização obrigatória em endpoints
  - Toda entidade segue o padrão canônico do projeto
  - Auditoria em todas operações de escrita
  ```

**pattern-catalog.md**
- **O que é:** Catálogo de padrões de código
- **O que contém:**
  - Patterns em 6 categorias (Entity, Service, Controller, Repository, Security, Audit)
  - Para cada pattern: nome, descrição, threshold, exemplo canônico, quando usar, anti-patterns
- **Gerado por:** `/bootstrap-brownfield` (skill analyze-codebase-patterns)
- **Usado por:** roadmap-create-spec, roadmap-plan, roadmap-implement, validate-implementation
- **Exemplo de conteúdo:**
  ```
  DAT-01: Entidade seguindo o padrão canônico de persistência
  Threshold: 95% adoption
  Exemplo: ExampleEntity.ext:24-85
  Quando usar: Todas as entidades persistentes
  Anti-pattern: Persistir fora do padrão canônico do projeto
  ```

**glossary.md**
- **O que é:** Dicionário de termos do domínio
- **O que contém:**
  - Termos canônicos
  - Definições
  - Sinônimos (deprecated)
  - Relacionamentos
  - Categorias
- **Gerado por:** `/bootstrap-brownfield` (skill extract-domain-terms)
- **Usado por:** roadmap-create-spec (disambiguation), roadmap-implement
- **Exemplo de conteúdo:**
  ```
  TermoCanônico
  Definição: definição do conceito de domínio
  Sinônimos: TermoLegado (deprecated), OutroTermo (deprecated)
  Relaciona-se com: EntidadeRelacionada, OutroConceito
  Categoria: Core Domain
  ```

**protected-areas.md**
- **O que é:** Lista de arquivos sensíveis
- **O que contém:**
  - File paths
  - Categorias (Compliance & Audit, Data Integrity, Security, Performance Critical, Customer Facing, Legacy Constraints)
  - Policy tiers (ALLOWED, ALLOWED-WITH-REVIEW, RESTRICTED, FORBIDDEN)
  - Confidence level
  - Razão da classificação
- **Gerado por:** `/bootstrap-brownfield` (skill detect-protected-areas)
- **Usado por:** roadmap-implement (checkpoint protected areas)
- **Exemplo de conteúdo:**
  ```
  File: src/.../audit/AuditLogWriter.java
  Categorias: Compliance & Audit, Data Integrity
  Policy: RESTRICTED
  Confidence: high
  Razão: Escreve logs de auditoria, modificações requerem aprovação de compliance
  ```

**bootstrap-report.md**
- **O que é:** Report consolidado do bootstrap
- **O que contém:**
  - Artifacts produzidos
  - Summary findings
  - Critical warnings
  - Cross-validation results
  - Coverage gaps
  - Recommended next steps
  - Skill execution metadata
  - Acceptance criteria
- **Gerado por:** `/bootstrap-brownfield`
- **Usado por:** Review de bootstrap
- **Exemplo de conteúdo:**
  ```
  Artifacts: pattern-catalog.md, glossary.md, protected-areas.md
  Patterns found: 25
  Terms extracted: 150
  Protected areas: 45
  Warnings: 3 patterns com adoption < 50%
  Cross-validation: 2 inconsistências encontradas
  ```

**coding-conventions.md**
- **O que é:** Documento de convenções de código
- **O que contém:**
  - Security conventions
  - Error handling conventions
  - Compliance conventions (autorização)
  - Logging conventions
  - Testing conventions
- **Gerado por:** `/bootstrap-coding-conventions`
- **Usado por:** roadmap-implement, validate-implementation
- **Exemplo de conteúdo:**
  ```
  Security:
  - Sempre validar autorização em endpoints
  - Usar o mecanismo de autorização canônico em controllers
  
  Error Handling:
  - Sempre logar exceções com o context de autorização
  - Usar ErrorResponse DTO padronizado
  ```

### Arquivos em docs/sdd/specs/{feature-id}/ (Artifacts de Feature)

**spec.md**
- **O que é:** Especificação técnica da feature
- **O que contém:**
  - Problem statement (baseado em código)
  - Goal
  - Divergences with ticket
  - Parallel specs (scan de neighbors)
  - Deliverables (arquivos específicos)
  - Out of scope
  - Acceptance criteria (verificáveis)
  - Pattern references
  - Compliance notes
  - Definition of done
- **Gerado por:** `/roadmap-create-spec`
- **Usado por:** roadmap-plan, roadmap-tasks, roadmap-implement
- **Exemplo de conteúdo:**
  ```
  Problem: ExampleEntity não está integrada com a camada de persistência existente
  Goal: Integrar a entidade seguindo o padrão canônico de persistência do projeto
  Deliverables:
  - MODIFIED: ExampleEntity.ext (aplicar o padrão canônico de persistência)
  Acceptance Criteria:
  - AC1: Configuração canônica presente em ExampleEntity.ext
  - AC2: A camada de persistência é acionada em insert/update/delete
  ```

**plan.md**
- **O que é:** Plano técnico de implementação
- **O que contém:**
  - Current state
  - Implementation approach
  - Phases (1-3 arquivos cada)
  - Steps concretos (file, line range, ação)
  - Verification
  - Protected areas impact
  - Risk assessment
  - Acceptance criteria mapping
  - Open questions
- **Gerado por:** `/roadmap-plan`
- **Usado por:** roadmap-tasks, roadmap-implement
- **Exemplo de conteúdo:**
  ```
  Phase 1: Integrar ExampleEntity com a camada de persistência canônica
  Files: ExampleEntity.ext
  
  Step 1: Add imports (line 8)
  - import (dependências exigidas pelo padrão canônico)
  
  Step 2: Aplicar a configuração canônica de persistência (line 24)
  - Follow ExampleEntity.ext:24-53 pattern (o padrão canônico do projeto)
  
  Verification: Configuração canônica presente, camada de persistência acionada
  ```

**tasks.md**
- **O que é:** Lista de tasks atômicas
- **O que contém:**
  - Para cada task:
    - Status (Pending/In Progress/Completed)
    - Phase
    - File(s)
    - Depends on
    - Priority
    - Description
    - Steps
    - Done criteria (verificáveis)
    - Pattern reference
  - Implementation Summary (após implementação)
- **Gerado por:** `/roadmap-tasks`
- **Atualizado por:** `/roadmap-implement`
- **Usado por:** roadmap-implement
- **Exemplo de conteúdo:**
  ```
  Task 1: Add imports to ExampleEntity
  Status: Pending
  Phase: Phase 1
  File: ExampleEntity.ext
  Depends on: None
  Priority: High
  Description: Add imports exigidos pelo padrão canônico de persistência
  Steps:
  1. Open ExampleEntity.ext
  2. Add imports at line 8
  Done Criteria:
  - imports do padrão canônico presentes
  Pattern Reference: ExampleEntity.ext:8-10
  ```

---

## Estrutura do Sistema

```
framework/                          # FONTE NEUTRA (edite aqui; o instalador gera o layout da ferramenta)
├── commands/                       # 27 workflows → viram /comandos na sua ferramenta
│   ├── Bootstrap (11): sdd-init, bootstrap-* (brownfield, constitution, coding-conventions,
│   │                   glossary, select-examples, generate-examples, multi-project, business-rules),
│   │                   build-reference-standard, auto-sdd-bootstrap
│   ├── Roadmap (4):    roadmap-create-spec · roadmap-plan · roadmap-tasks · roadmap-implement
│   ├── Validation (8): validate-ticket-quality · spec-delta-markers · validate-spec-size ·
│   │                   validate-implementation · validate-artifact-staleness · validate-business-rules ·
│   │                   audit-against-standard · objective-to-sdd
│   └── Utility (4):    sdd (conductor) · ticket-to-sdd · compare-spec-vs-implementation · generate-enforcement
├── rules/                          # Governança sempre-ativa
│   ├── checkpoint-discipline.md    # 5 checkpoints obrigatórios + 3 soft
│   └── sdd-principles.md           # 10 princípios SDD binding
├── hooks/                          # Hooks pre/post em Python (Claude Code) — determinísticos, zero speclok
│   ├── scope_guard.py              # PreToolUse: bloqueia (exit 2) edição fora do escopo da task ativa
│   ├── compile_check.py            # PostToolUse: roda o build do config e devolve os primeiros erros
│   └── _common.py · sdd.config.example.yaml
├── scripts/                        # scan-neighbors (.sh/.ps1/.bat) — detecção de trabalho paralelo
└── docs/                           # QUICK-START.md · FRAMEWORK-REFERENCE.md (este arquivo)
```

Estrutura de topo do repositório:
```
<repo>/                        # a pasta do framework (clonável / dropável)
├── install.sh · install.ps1   # materializam framework/ na sua ferramenta (8 alvos)
├── README.md                  # visão geral + instalação
├── AGENTS.md                  # contexto do projeto (placeholders calibráveis)
├── dependencies.example.yaml  # schema do registry (o real é gerado por descoberta)
├── reference/                 # PADRÃO DE REFERÊNCIA central (golden standard)
│   ├── README.md              # conceito, precedência, como popular
│   └── objectives/            # 8 pacotes: performance, security, reliability, cost, dependencies, observability, maintainability, accessibility
├── shared/glossary.md         # vocabulário compartilhado (fatia do padrão)
├── skills/                    # 3 skills de bootstrap/análise
└── framework/                 # FONTE NEUTRA (ver acima)
```

**Três portas de entrada** para o pipeline: um **ticket** (`/roadmap-create-spec`), um **padrão estrutural** (`/audit-against-standard`), ou um **objetivo/sintoma** (`/objective-to-sdd`). Todas convergem em spec → plan → tasks → implement.

---

## Rules (Governança)

### checkpoint-discipline.md

**Trigger:** `always_on` (aplicado em toda interação)

**5 Checkpoints Obrigatórios:**

1. **Protected Areas** - Antes de modificar arquivo em `protected-areas.md`
   - State file + categories + policy tier
   - RESTRICTED → request approval, WAIT
   - FORBIDDEN → refuse

2. **Destructive Operations** - Antes de deletar/modificar irreversivelmente
   - State what will be destroyed
   - State why it's right
   - State recovery path
   - WAIT confirmation

3. **Artifact Conflicts** - Quando artifacts SDD conflitam
   - State conflict explicitly
   - Propose interpretation
   - WAIT resolution

4. **Underspecified Spec** - Quando spec não responde pergunta crítica
   - State the gap
   - Propose 2-3 interpretations
   - WAIT spec amendment

5. **Between Phases** - Após completar spec/plan/tasks
   - Surface what was produced
   - Identify open questions
   - WAIT acceptance

**3 Checkpoints Soft:**
- Pattern deviation
- New glossary term
- Threshold downgrade

### sdd-principles.md

**Trigger:** `always_on`

**10 Princípios Binding:**

1. **Spec before code** - No implementation without spec
2. **Plan before implementation** - Plan reviewed BEFORE coding
3. **Constitution is authoritative** - Constitution wins conflicts
4. **Glossary is vocabulary** - Code uses canonical terms
5. **Pattern catalog is convention** - Code follows patterns (98% threshold for security)
6. **Protected areas have policies** - Silence = RESTRICTED
7. **Tests are part of change** - Not "I'll add later"
8. **Honest uncertainty** - Report confidence, don't perform it
9. **Reversibility bias** - Prefer more reversible path
10. **Scope discipline** - Spec defines scope, no "while I was here"

**Conflict Resolution Order:**
```
Compliance > Security > Constitution > Glossary/Patterns > Spec/Plan > Style
```

---

## Scripts

### scan-neighbors.sh

**Localização:** `framework/scripts/scan-neighbors.sh`

**Propósito:** Detectar branches paralelas ativas para prevenir trabalho duplicado e conflitos

**Uso:**
```bash
bash framework/scripts/scan-neighbors.sh <fase> <jira-id> [padrão-branch]
```

**Parâmetros:**
- `fase`: spec | plan | tasks | implement
- `jira-id`: ID do ticket atual
- `padrão-branch`: (opcional) Regex para filtrar branches

**Processo:**
1. Fetch branches ativas (não merged em main)
2. Extrai JIRA-ID do nome da branch
3. Mostra autor e último commit
4. Lê spec.md/plan.md de cada vizinho
5. Output: NEIGHBORS_COUNT + lista de branches

**Usado em:**
- `roadmap-create-spec` (Step 4.7): Detecta overlap conceitual
- `roadmap-implement` (Step 11): Detecta conflitos pós-implementação

---

## Hooks (pre/post — só Claude Code)

Enquanto as *rules* são governança por prompt (o agente é instruído a honrar), os **hooks** são gates
**determinísticos em Python** que o modelo não consegue desobedecer. Instalados pelo alvo `--claude`
(único com mecanismo `settings.json`). Fonte em `framework/hooks/`, zero dependência de speclok/Java.

### scope_guard.py — PreToolUse
**Dispara:** antes de `Edit|Write|MultiEdit|NotebookEdit`.
**Faz:** se há uma task ativa (`.sdd/current-task`) e a edição é **fora** de `arquivos_permitidos`, bloqueia (`exit 2`) e devolve a razão ao agente. Sem task ativa → modo `warn` (libera e avisa).

### compile_check.py — PostToolUse
**Dispara:** depois da edição.
**Faz:** roda `build.command` do `.sdd/config.yaml`; se falha, devolve as primeiras `max_error_lines` linhas de erro ao agente. Sem comando configurado → no-op.

**Instalação e armamento:** `install --claude` gera `.sdd/hooks/`, `.sdd/config.yaml` (de `sdd.config.example.yaml`), `.sdd/current-task` e o bloco `hooks` no `.claude/settings.json`. **Dormente e fail-open** por padrão (não atrapalha nada). Para armar: escreva o id da task em `.sdd/current-task`, crie `.sdd/tasks/<id>.yaml` com `arquivos_permitidos`, e preencha `build.command`. Requer **PyYAML** (`pip install pyyaml`); sem ele, modo seguro (no-op).

> **3 níveis de enforcement:** (1) prompt/rules [toda ferramenta] · (2) CI via `/generate-enforcement` [CODEOWNERS/branch-protection] · (3) hooks de editor [este — Python no Claude Code].

---

## Bootstrap Workflows

### 1. bootstrap-constitution

**Comando:** `/bootstrap-constitution`

**Quando usar:** Primeira vez no projeto

**Produz:** `docs/sdd/constitution.md`

**Conteúdo:**
- Princípios do projeto
- Domain hint (ex: "{domain}")
- Compliance profile (ex: "{compliance-profile}")
- Non-negotiables

**Tempo:** 15-30 min

---

### 2. bootstrap-brownfield

**Comando:** `/bootstrap-brownfield`

**Quando usar:** Primeira vez em codebase existente

**Pré-requisitos:** `constitution.md`

**Processo:**
1. Executa 3 skills em sequência:
   - `analyze-codebase-patterns` → `pattern-catalog.md`
   - `extract-domain-terms` → `glossary.md`
   - `detect-protected-areas` → `protected-areas.md`
2. Cross-validation entre artifacts
3. Produz `bootstrap-report.md`

**Produz:**
- `docs/sdd/pattern-catalog.md` (patterns em 6 categorias)
- `docs/sdd/glossary.md` (vocabulário canônico)
- `docs/sdd/protected-areas.md` (áreas sensíveis)
- `docs/sdd/bootstrap-report.md` (consolidado)

**Tempo:** 2-4 horas

**Validação:** Self-validation de cada skill, cross-validation entre artifacts

---

### 3. bootstrap-coding-conventions

**Comando:** `/bootstrap-coding-conventions`

**Produz:** `docs/sdd/coding-conventions.md`

**Foco:** Security, error handling, compliance (autorização)

**Tempo:** 30-60 min

---

### 4. bootstrap-glossary

**Comando:** `/bootstrap-glossary`

**Produz:** `docs/sdd/glossary.md` (isolado)

**Quando usar:** Atualizar glossário sem re-executar bootstrap completo

**Tempo:** 20-40 min

---

### 5. bootstrap-select-examples

**Comando:** `/bootstrap-select-examples`

**Pré-requisitos:** `pattern-catalog.md`

**Produz:** `docs/sdd/examples/` (exemplos canônicos do código existente)

**Processo:** Seleciona exemplos completos para cada pattern

**Tempo:** 30-60 min

---

### 6. bootstrap-generate-examples

**Comando:** `/bootstrap-generate-examples`

**Produz:** `docs/sdd/examples/generated/`

**Quando usar:** Patterns sem exemplos canônicos no codebase

**IMPORTANTE:** NÃO para produção, apenas referência

**Tempo:** 20-40 min

---

### 7. bootstrap-multi-project

**Comando:** `/bootstrap-multi-project`

**Quando usar:** Bootstrap em todos os projetos do workspace de uma vez

**Processo:** Executa bootstrap completo em cada projeto

**Tempo:** 8-16 horas (todos projetos)

---

### 8. auto-sdd-bootstrap

**Comando:** `/auto-sdd-bootstrap`

**Quando usar:** Bootstrap automático completo + spec de ticket

**Processo:**
1. Executa bootstrap-brownfield
2. Cria spec a partir de ticket

**Tempo:** 2-5 horas

---

## Roadmap Pipeline

### 1. validate-ticket-quality

**Comando:** `/validate-ticket-quality`

**Quando usar:** Antes de criar spec

**Processo:**
1. Analisa campos do ticket
2. Identifica gaps
3. Identifica ambiguidades
4. Calcula score (0-100)

**Output:** Report com score, gaps, ambiguidades, clarifications needed

**Score mínimo:** 60 (abaixo disso, retornar ticket)

**Tempo:** 5-15 min

---

### 2. roadmap-create-spec

**Comando:** `/roadmap-create-spec`

**Quando usar:** Após ticket validado (score >= 60)

**Pré-requisitos:** SDD artifacts base (constitution, pattern-catalog, glossary, protected-areas)

**Processo (7 steps):**

1. **Load SDD artifacts** - Carrega 4 artifacts base
2. **Code analysis** - Analisa código relacionado (entidades, services, controllers, repositories, DTOs, tests, migrations)
3. **Disambiguation** - Resolve termos ambíguos (ex: "schema" = DDL? documentation? annotations?)
4. **Pattern comparison** - Compara com 2+ features similares completas
5. **Canonical example diff** - Compara linha-a-linha com exemplo canônico
6. **Inverse verification** - Busca evidência que contradiga conclusão
7. **Cross-validation** - Valida findings
8. **Scan neighbors** (Step 4.7) - Executa `scan-neighbors.sh`, detecta overlap
9. **Generate spec.md** - Cria especificação
10. **Self-validation** - Valida spec antes de apresentar
11. **Present for review** - Apresenta com confidence level

**Produz:** `docs/sdd/specs/{feature-id}/spec.md`

**Estrutura da spec:**
- Problem statement (baseado em código)
- Goal
- Divergences with ticket
- **Parallel specs** (scan de neighbors - mandatory)
- Deliverables (arquivos específicos)
- Out of scope
- Acceptance criteria (verificáveis)
- Pattern references
- Compliance notes
- Definition of done

**Tempo:** 30-60 min

**Anti-patterns evitados:**
- Ticket-as-truth
- Phantom out-of-scope
- Ambiguity pass-through
- Pattern blindness
- Confirmation bias
- Parallel blindness

---

### 3. roadmap-plan

**Comando:** `/roadmap-plan`

**Quando usar:** Após spec aceito + delta markers validados

**Pré-requisitos:** `spec.md` aceito, `/spec-delta-markers` passou

**Processo (6 steps):**

1. **Load context** - Carrega spec + 4 artifacts base
2. **Read canonical examples** - Lê exemplos citados na spec
3. **Read target files** - Lê estado atual dos arquivos
4. **Generate plan.md** - Cria plano técnico
5. **Validate vs spec** - Verifica cobertura de deliverables e ACs
6. **Present for review** - Apresenta com risk assessment

**Produz:** `docs/sdd/specs/{feature-id}/plan.md`

**Estrutura do plan:**
- Current state
- Implementation approach
- Phases (1-3 arquivos cada)
  - Steps concretos (file, line range, ação)
  - Verification
- Protected areas impact
- Risk assessment
- Acceptance criteria mapping
- Open questions

**Tempo:** 20-40 min

**Regras:**
- Plan não pode introduzir deliverables não na spec
- Cada AC da spec deve mapear para step
- Fases pequenas (1-3 arquivos)

---

### 4. roadmap-tasks

**Comando:** `/roadmap-tasks`

**Quando usar:** Após plan aceito

**Pré-requisitos:** `plan.md` aceito

**Processo (5 steps):**

1. **Load context** - Carrega plan, spec, pattern-catalog, protected-areas
2. **Identify task boundaries** - Decompõe fases em tasks (1 arquivo por task preferido)
3. **Generate tasks.md** - Cria lista de tasks
4. **Validate vs plan/spec** - Verifica cobertura e dependencies
5. **Present for review** - Apresenta com dependency graph

**Produz:** `docs/sdd/specs/{feature-id}/tasks.md`

**Estrutura de cada task:**
- Status (Pending)
- Phase
- File(s)
- Depends on
- Priority
- Description
- Steps
- Done criteria (verificáveis)
- Pattern reference

**Tempo:** 15-30 min

**Regras:**
- Tasks atômicas e verificáveis
- Ordenadas por dependência
- Test tasks seguem implementation tasks
- Nenhuma task inicia como Completed

---

### 5. roadmap-implement

**Comando:** `/roadmap-implement`

**Quando usar:** Após tasks aceitas

**Pré-requisitos:** `tasks.md` aceito

**Processo (11 steps por task):**

1. **Load context** - Carrega tasks, plan, spec + 4 artifacts base
2. **Select next task** - Escolhe task com dependencies completas
3. **Read canonical example** - Lê exemplo canônico
4. **Read target file** - Lê estado atual
5. **Protected area checkpoint** - Se protected area:
   - State file + categories + policy tier
   - RESTRICTED → request approval, WAIT
   - FORBIDDEN → refuse
6. **Implement task** - Faz mudanças:
   - Match canonical example
   - Preserve code style
   - Use glossary terms
   - Add only what task specifies
   - Imports at top
   - No TODO comments
7. **Verify done criteria** - Verifica cada criterion
8. **Update tasks.md** - Muda status para Completed
9. **Report and continue** - Reporta, pergunta se continuar
10. **Final validation** (após todas tasks) - Verifica todos ACs da spec
11. **Post-impl conflict check** (Step 11) - Executa `scan-neighbors.sh`:
    - Detecta novos branches
    - Detecta conflitos
    - Se conflicts: STOP, resolver

**Produz:**
- Código modificado
- `tasks.md` atualizado (status + Implementation Summary)
- `plan.md` atualizado (phase statuses)

**Tempo:** Variável (depende da complexidade)

**Regras:**
- 1 task por vez
- Checkpoint protected areas obrigatório
- Post-impl conflict check obrigatório
- ÚNICO workflow que modifica código

---

## Validation Workflows

### 1. spec-delta-markers

**Comando:** `/spec-delta-markers`

**Quando usar:** Após criar spec, antes de plan

**Valida:**
- Spec usa ADDED/MODIFIED/REMOVED
- Delta ratio >= 50%
- Não viola constitution
- Não viola protected-areas

**Tempo:** 5-10 min

---

### 2. validate-spec-size

**Comando:** `/validate-spec-size`

**Quando usar:** Antes de plan

**Valida:**
- Spec não está muito grande
- > 10 deliverables → considerar split
- > 20 ACs → considerar split

**Tempo:** 5-10 min

---

### 3. compare-spec-vs-implementation

**Comando:** `/compare-spec-vs-implementation`

**Quando usar:** Após implementação

**Valida:**
- Implementação segue spec
- Deliverables implementados
- Sem implementações fora do escopo

**Tempo:** 10-20 min

---

### 4. validate-implementation

**Comando:** `/validate-implementation`

**Quando usar:** Após implementação

**Valida:**
- Código segue patterns
- Código respeita constitution
- Código respeita protected-areas

**Produz:** Report de compliance

**Tempo:** 10-20 min

---

### 5. ticket-to-sdd

**Comando:** `/ticket-to-sdd`

**Quando usar:** Bootstrap rápido de ticket JSON

**Processo:**
1. Parse ticket JSON
2. Extrai contexto
3. Inicializa artifacts SDD
4. Cria spec inicial

**Tempo:** 10-20 min

---

## Artifacts SDD

### Artifacts Base (em docs/sdd/)

**constitution.md**
- Princípios do projeto
- Domain hint, compliance profile
- Non-negotiables
- **Autoritativo:** Conflitos → constitution wins

**pattern-catalog.md**
- Patterns em 6 categorias
- Thresholds (98% para security)
- Exemplos canônicos (file:line)
- **Convenção:** Código segue patterns

**glossary.md**
- Vocabulário canônico
- Termos de domínio
- Definições, relacionamentos
- **Vocabulário:** Código usa termos canônicos

**protected-areas.md**
- Áreas sensíveis
- Policy tiers: ALLOWED, ALLOWED-WITH-REVIEW, RESTRICTED, FORBIDDEN
- **Proteção:** Silêncio = RESTRICTED

### Artifacts Feature (em docs/sdd/specs/{feature-id}/)

**spec.md**
- Problem statement, goal
- Deliverables, acceptance criteria
- Pattern references
- Parallel specs scan

**plan.md**
- Implementation approach
- Phases e steps
- Protected areas impact
- Risk assessment

**tasks.md**
- Tasks atômicas
- Dependencies, done criteria
- Pattern references

---

## Fluxo de Trabalho

### Setup Inicial (Uma vez)

```
1. /bootstrap-constitution
   → docs/sdd/constitution.md

2. /bootstrap-brownfield
   → docs/sdd/pattern-catalog.md
   → docs/sdd/glossary.md
   → docs/sdd/protected-areas.md
   → docs/sdd/bootstrap-report.md

3. /bootstrap-select-examples
   → docs/sdd/examples/

Tempo total: 2-4 horas
```

### Desenvolvimento de Feature (Por feature)

```
Ticket
    ↓
1. /validate-ticket-quality
   Score >= 60? → Continue
   Score < 60? → Return ticket
    ↓
2. /roadmap-create-spec
   - Code analysis
   - Pattern comparison
   - Scan neighbors
   → docs/sdd/specs/{id}/spec.md
    ↓
3. /spec-delta-markers
   Delta >= 50%? → Continue
   Delta < 50%? → Revise spec
    ↓
4. /roadmap-plan
   → docs/sdd/specs/{id}/plan.md
    ↓
5. /roadmap-tasks
   → docs/sdd/specs/{id}/tasks.md
    ↓
6. /roadmap-implement
   - 1 task por vez
   - Checkpoint protected areas
   - Post-impl conflict check
   → Código modificado
    ↓
7. /validate-implementation
   → Compliance report

Tempo total: 1.5-3 horas (sem implementação)
```

---

## Guia Rápido

### Comandos Essenciais

**Setup:**
```bash
/bootstrap-constitution
/bootstrap-brownfield
```

**Per Feature:**
```bash
/validate-ticket-quality
/roadmap-create-spec
/spec-delta-markers
/roadmap-plan
/roadmap-tasks
/roadmap-implement
/validate-implementation
```

**Script:**
```bash
bash framework/scripts/scan-neighbors.sh spec {JIRA-ID}
```

### Regras de Ouro

1. **Codebase é source of truth** - Não ticket, não suposições
2. **Spec before code** - Não implemente sem spec
3. **Plan before implementation** - Não implemente sem plan
4. **1 task por vez** - Não batch tasks
5. **Checkpoint protected areas** - Sempre validar antes de modificar
6. **Scan neighbors** - Sempre executar em spec e implementação
7. **Tests são parte da mudança** - Não "adiciono depois"
8. **Honest uncertainty** - Se não tem certeza, diga

### Casos Especiais

**Mudanças triviais** (typo, formatting):
- Não precisa de spec completa
- Use commit message de uma linha
- Checkpoints ainda aplicam

**Emergências** (hotfix, security):
- Checkpoint 5 pode ser relaxado
- Checkpoints 1-4 mandatory
- Documentar pós-fato

**Multi-feature specs:**
- validate-spec-size recomendará split
- Split em múltiplas specs

### Troubleshooting

**Score do ticket < 60**
→ Retorne ticket para clarificação

**Spec delta ratio < 50%**
→ Adicione mais delta markers

**Protected area é RESTRICTED**
→ Request approval, WAIT

**scan-neighbors.sh detecta conflito**
→ STOP, coordenar com outro dev

---

## Métricas e Benefícios

### Métricas Rastreáveis

- Ticket Quality Score (target: >= 60)
- Spec Delta Ratio (target: >= 50%)
- Pattern Adoption (%)
- Protected Areas Compliance (%)
- Parallel Conflict Rate (target: < 5%)

### O que a evidência sustenta (e o que não)

> **Honestidade acima de marketing** (é um dos nossos princípios). Não prometemos percentuais
> de ganho — a literatura **não valida** números desse tipo, e num RCT devs experientes foram
> *19% mais lentos* com IA achando que eram ~20% mais rápidos (METR 2025). Veja `EVIDENCE.md`
> na raiz para os achados com citações.

**Bem fundamentado pela pesquisa:**
- **Vocabulário canônico reduz má-interpretação** — ambiguidades persistentes escapam de times
  inteiros e só não causam dano por contexto tácito que o agente não tem (Berry et al. 2020).
- **Rastreabilidade spec→código** correlaciona com **menor taxa de defeitos** (Rempel & Mäder,
  IEEE TSE 2016).
- **Governança humana em brownfield** — agentes caem para ~18–23% em código real/proprietário
  (SWE-Bench Pro 2025); falhas dominadas por má-interpretação de restrição.
- **Verificação adversarial** recupera casos que um agente sozinho falha (+22%, 2025).

**Motivado, mas NÃO comprovado (tratar como aposta racional):**
- "Specs reduzem defeitos" — o próprio campo de RE admite validação empírica fraca
  (Frattini et al. 2021/2023).
- Ganho de velocidade com IA — **não** é garantido; medir resultado real, não presumir.

**Métricas que o framework realmente rastreia** (operacionais, não benefícios prometidos):
Ticket Quality Score (≥60) · Spec Delta Ratio (≥50%) · Pattern Adoption (%) ·
Protected Areas Compliance (%) · Parallel Conflict Rate (<5%).

---

## Workflows adicionais (referência rápida)

Estes workflows existem em `framework/commands/` e completam os do índice acima.
As seções em prosa deste README cobrem os principais; os abaixo são os complementares:

- **`/validate-artifact-staleness`** — Após implementar uma spec, detecta drift entre código
  e os artifacts base (glossary, pattern-catalog, protected-areas, constitution) e propõe
  updates com checkpoint discipline (glossary auto; protected-areas e constitution bloqueiam
  aguardando aprovação). Fecha o loop de feedback do SDD.
- **`/bootstrap-business-rules`** — Extrai *candidatos* de regra de negócio do código
  brownfield (`BR-CAND-*`), ranqueados por confiança, como fila de curadoria. Detecção
  estática acha; o LLM só formula. Não produz o catálogo final.
- **`/validate-business-rules`** — Companion do anterior: valida cada `BR-CAND-*` contra o
  código atual e as áreas protegidas (âncora `file:line` ainda existe? valor mudou?
  contradições?) antes da curadoria humana.

---

**Versão do doc:** 1.1 (cobre framework 2.0.0)  
**Data:** 2026-08-14  
**Manutenção:** Atualizar após mudanças significativas no SDD
