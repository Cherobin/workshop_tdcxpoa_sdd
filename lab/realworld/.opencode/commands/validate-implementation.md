---
description: Validate ticket implementation against SDD patterns, constitution, and protected areas
---

# Workflow: /validate-implementation

Analisa a implementação de um ticket comparando:
- Código gerado vs diff do commit
- Conformidade com pattern-catalog.md
- Respeito a protected-areas.md
- Aderência à constitution.md
- Qualidade da spec (se existir)

## Quando usar

- Após implementar um ticket
- Antes de abrir PR (validação pré-commit)
- Durante code review (validação automática)
- Após merge (análise post-mortem)
- Para avaliar qualidade de implementação AI-generated

## Quando NÃO usar

- Código ainda em desenvolvimento (WIP)
- Ticket sem commit associado
- Mudanças triviais (typo, formatting)
- Código gerado por humano sem contexto SDD

## Pré-requisitos

### Estrutura esperada

```
workspace/
├── {project-name}/                     ← Projeto principal
│   ├── src/                            ← Código fonte
│   └── docs/sdd/                       ← Artifacts SDD
│       ├── constitution.md
│       ├── glossary.md
│       ├── pattern-catalog.md
│       ├── protected-areas.md
│       └── specs/{ticket-id}/          ← Spec do ticket (opcional)
│           ├── spec.md
│           ├── plan.md
│           └── tasks.md
│
└── workspace_apparent_commit_{hash}/    ← Resultado da implementação
    ├── {project-name}/                 ← Código implementado
    │   └── src/
    └── diff_files/                      ← Diffs do commit
        ├── commit_diff.txt              ← Diff completo
        ├── changed_files.txt            ← Lista de arquivos alterados
        └── {file}.diff                  ← Diffs individuais
```

### Informações necessárias

- [ ] Ticket ID (ex: PROJ-123)
- [ ] Commit hash (ex: 10ac297)
- [ ] Path do projeto original
- [ ] Path do workspace_apparent_commit

## Workflow Steps

### Step 1: Identificar contexto da implementação

**Inputs do usuário**:
```
Ticket ID: PROJ-123
Commit hash: 10ac297
Projeto: example-service
Path original: {workspace}/example-service
Path implementação: {temp}/workspace_apparent_commit_10ac297
```

**Validar estrutura**:
- [ ] Path original existe e tem docs/sdd/
- [ ] Path implementação existe
- [ ] diff_files/ existe com commit_diff.txt
- [ ] changed_files.txt lista arquivos modificados

Se estrutura inválida: STOP e solicitar correção.

### Step 2: Carregar artifacts SDD

Ler do projeto original:

```
docs/sdd/
├── constitution.md          → Princípios inegociáveis
├── glossary.md             → Termos canônicos
├── pattern-catalog.md      → Padrões esperados
├── protected-areas.md      → Áreas sensíveis
└── specs/{ticket-id}/      → Spec do ticket (se existir)
```

**Se spec não existe**: Workflow continua, mas marca como "sem spec" (validação parcial).

**Se spec existe**: Carrega spec.md, plan.md, tasks.md para validação completa.

### Step 3: Analisar diff do commit

Ler `diff_files/commit_diff.txt` e extrair:

**Métricas básicas**:
- Arquivos modificados (count)
- Linhas adicionadas (+)
- Linhas removidas (-)
- Arquivos novos (ADDED)
- Arquivos deletados (REMOVED)

**Arquivos críticos**:
- Cruza com `protected-areas.md`
- Identifica se algum arquivo modificado está em área protegida
- Extrai categoria de proteção (Compliance, Security, Data Integrity, etc.)

**Exemplo de output**:
```
Diff Analysis:
- Files changed: 3
- Lines added: 89
- Lines removed: 12
- Protected areas touched: 1
  - src/.../ExampleEntity.ext (Data Integrity)
```

### Step 4: Validar contra constitution.md

Para cada princípio na constitution, verificar conformidade:

#### 4.1 Princípios de Audit
```markdown
Princípio: "Toda mutação de {domain} é logada"
Validação:
- Buscar no diff: métodos que modificam entidades do domínio
- Verificar: presença de audit log calls
- Status: ✓ PASS / ⚠ WARNING / ✗ FAIL
```

#### 4.2 Princípios de Security
```markdown
Princípio: "Endpoints devem ter autenticação"
Validação:
- Buscar no diff: novos endpoints / handlers de API
- Verificar: anotações ou guards de segurança (autorização)
- Status: ✓ PASS / ⚠ WARNING / ✗ FAIL
```

#### 4.3 Princípios de Data Integrity
```markdown
Princípio: "CRUD em entidades críticas segue o padrão de persistência canônico"
Validação:
- Buscar no diff: entidades que fazem persistência
- Verificar: aderência ao padrão de persistência canônico do catálogo
- Status: ✓ PASS / ⚠ WARNING / ✗ FAIL
```

**Output**:
```
Constitution Compliance:
✓ Audit logging: PASS (audit calls found in modified methods)
⚠ Security: WARNING (new endpoint without explicit authorization)
✓ Data integrity: PASS (canonical persistence pattern used)
✗ Migration: FAIL (migration modifies existing schema)
```

### Step 5: Validar contra pattern-catalog.md

Para cada padrão relevante, verificar aderência:

#### 5.1 Padrões Arquiteturais
```markdown
Padrão: "Service Layer Pattern (90% adoption)"
Validação:
- Buscar no diff: novos services
- Verificar: convenção da camada de serviço (marcador/anotação de serviço)
- Verificar: injeção de dependências via constructor
- Status: ✓ PASS / ⚠ DEVIATION
```

#### 5.2 Padrões de Persistência
```markdown
Padrão: "Repository Pattern (100% adoption)"
Validação:
- Buscar no diff: novos repositories
- Verificar: estende a base de repositório do projeto
- Verificar: naming convention (*Repository)
- Status: ✓ PASS / ⚠ DEVIATION
```

#### 5.3 Padrões de API Contract
```markdown
Padrão: "DTO Pattern (87.5% adoption)"
Validação:
- Buscar no diff: novos endpoints
- Verificar: uso de DTOs (não entities direto)
- Verificar: naming convention (*DTO)
- Status: ✓ PASS / ⚠ DEVIATION
```

**Output**:
```
Pattern Compliance:
✓ Service Layer: PASS (follows pattern)
✓ Repository: PASS (extends project repository base)
⚠ DTO Pattern: DEVIATION (entity exposed directly in endpoint)
✓ Canonical persistence: PASS (pattern followed)
```

### Step 6: Validar contra protected-areas.md

Para cada arquivo modificado em área protegida:

#### 6.1 Identificar categoria
```markdown
Arquivo: src/.../AuditEntityListener.ext
Categoria: Compliance & Audit
Confidence: high
```

#### 6.2 Verificar action policy
```markdown
Action policy:
- ALLOWED: Read-only operations, bug fixes
- ALLOWED-WITH-REVIEW: Performance optimizations
- RESTRICTED: Changes to audit field mapping
- FORBIDDEN: Removing audit fields
```

#### 6.3 Classificar mudança
```markdown
Mudança detectada: Modified audit field mapping
Classificação: RESTRICTED
Approval required: Compliance reviewer
```

**Output**:
```
Protected Areas:
⚠ src/.../ExampleEntity.ext (Data Integrity)
  - Action: MODIFIED (aligned entity with canonical persistence pattern)
  - Policy: ALLOWED-WITH-REVIEW
  - Approval: Database administrator review required
  
✓ No FORBIDDEN actions detected
```

### Step 7: Validar contra spec (se existir)

Se `docs/sdd/specs/{ticket-id}/spec.md` existe:

#### 7.1 Comparar escopo
```markdown
Spec declarou:
- ADDED: canonical persistence wiring (create)
- ADDED: canonical persistence wiring (update)
- ADDED: canonical persistence wiring (delete)

Diff implementou:
- ADDED: create wiring ✓
- ADDED: update wiring ✓
- ADDED: delete wiring ✓
- MODIFIED: import consolidation ⚠ (não estava na spec)
```

#### 7.2 Verificar completude
```markdown
Acceptance Criteria:
- "Database operations should work correctly" → Não verificável no diff
- "Canonical persistence integration" → ✓ Implementado

Status: PARTIAL (acceptance criteria não totalmente verificável)
```

**Output**:
```
Spec Compliance:
✓ Scope: PASS (all declared changes implemented)
⚠ Extra changes: WARNING (import consolidation not in spec)
⚠ Acceptance criteria: PARTIAL (needs manual testing)
```

### Step 7.5: Fidelidade e adequação de testes

Duas checagens motivadas pela evidência (o modo de falha dominante de agentes é *ação
infiel*, não falta de conhecimento; e "testes passando" ≠ correto — ver `EVIDENCE.md`).

**Fidelidade da mudança** (taxonomia MIRAGE) — a implementação é fiel a:
1. **Spec/instruções** — faz o que a spec pediu, sem escopo extra e sem AC faltando?
2. **Decisões anteriores** — respeita o que foi aceito no plan/tasks?
3. **Código real** — é consistente com o que o código de fato faz (não com uma versão presumida)?

Qualquer eixo que falhe vira finding (não passa silenciosamente).

**Adequação dos testes** — não basta "os testes passam":
- Os testes **asseveram comportamento** (verificam saída/efeito), não só executam o código?
- Há caso **negativo/edge** para o comportamento novo?
- Em caminho crítico (protected area / segurança / dados), há verificação **end-to-end/humana** além do teste unitário?

```
Faithfulness & Tests:
✓ Faithful to spec/decisions/code
⚠ Test adequacy: WARNING (happy-path only; no negative case for X)
⚠ Critical path: needs end-to-end verification (touches audit/)
```

### Step 8: Analisar qualidade do código

Heurísticas de qualidade:

#### 8.1 Naming conventions
```markdown
Verificar:
- Classes seguem PascalCase
- Métodos seguem camelCase
- Constantes seguem UPPER_SNAKE_CASE
- Packages/módulos seguem lowercase
```

#### 8.2 Code smells
```markdown
Detectar:
- Métodos muito longos (>50 linhas)
- Classes muito grandes (>500 linhas)
- Duplicação de código
- Magic numbers
- Comentários TODO/FIXME
```

#### 8.3 Imports e dependencies
```markdown
Verificar:
- Imports não usados
- Imports wildcards (broad namespace imports)
- Dependências circulares
```

**Output**:
```
Code Quality:
✓ Naming conventions: PASS
⚠ Code smells: WARNING (1 TODO comment found)
✓ Imports: PASS (specific imports, no wildcards)
```

### Step 9: Gerar relatório de validação

Criar `validation-report-{ticket-id}.md`:

```markdown
# Implementation Validation Report

**Ticket**: PROJ-123
**Commit**: 10ac297
**Project**: example-service
**Validated**: 2026-05-18T13:30:00Z
**Validator**: AI agent (SDD Framework)

---

## Executive Summary

**Overall Status**: ⚠ PASS WITH WARNINGS

- Constitution compliance: 3/4 checks passed
- Pattern compliance: 3/4 patterns followed
- Protected areas: 1 area touched (review required)
- Spec compliance: Scope matched, extra changes detected
- Code quality: Good (1 minor warning)

**Recommendation**: APPROVE with conditions
- Require DBA review for persistence changes
- Add authorization to new endpoint
- Remove TODO comment or create follow-up ticket

---

## Diff Analysis

**Files changed**: 1
- src/.../ExampleEntity.ext

**Lines changed**: +77 / -12 = 89 net additions

**Change type**: MODIFIED (existing entity enhanced)

**Protected areas touched**: 1
- Data Integrity (confidence: low)

---

## Constitution Compliance

| Principle | Status | Details |
|---|---|---|
| Audit logging | ✓ PASS | Audit fields inherited from base class |
| Security | ⚠ WARNING | Entity-level, no endpoint changes |
| Data integrity | ✓ PASS | Canonical persistence pattern implemented |
| Migrations | ✓ PASS | No migration changes |

**Critical violations**: 0
**Warnings**: 1

---

## Pattern Compliance

| Pattern | Expected | Actual | Status |
|---|---|---|---|
| Service Layer | 90% | N/A | ✓ N/A (no services modified) |
| Repository | 100% | N/A | ✓ N/A (no repos modified) |
| DTO Pattern | 87.5% | N/A | ✓ N/A (no DTOs modified) |
| Canonical persistence | 98% | 100% | ✓ PASS |

**Deviations**: 0
**Pattern adoption improved**: Canonical persistence (entity now compliant)

---

## Protected Areas

### Area: ExampleEntity.ext

**Category**: Data Integrity (low confidence)
**Reason**: Entity following the canonical persistence pattern

**Changes detected**:
- ADDED: create persistence wiring
- ADDED: update persistence wiring
- ADDED: delete persistence wiring
- MODIFIED: imports (consolidated)

**Action policy**: ALLOWED-WITH-REVIEW
**Approval required**: Database administrator

**Risk assessment**: LOW
- No breaking changes to existing API
- Persistence routines already exist in database
- Wiring only maps to existing routines

---

## Spec Compliance

**Spec found**: ✓ docs/sdd/specs/PROJ-123/spec.md

### Scope Validation

| Declared in Spec | Implemented | Status |
|---|---|---|
| Add create wiring | ✓ | ✓ PASS |
| Add update wiring | ✓ | ✓ PASS |
| Add delete wiring | ✓ | ✓ PASS |
| Import consolidation | ✗ | ⚠ EXTRA |

**Extra changes**: 1
- Imports consolidated (broad import → specific imports)
- Rationale: Code quality improvement (not in spec but beneficial)

### Acceptance Criteria

- "Database operations should work correctly" → ⚠ NEEDS TESTING
- "Canonical persistence integration" → ✓ IMPLEMENTED

**Status**: PARTIAL (manual testing required)

---

## Code Quality

### Naming Conventions: ✓ PASS
- Class name: ExampleEntity (PascalCase) ✓
- Package/module: com.example... (lowercase) ✓

### Code Smells: ⚠ MINOR
- No long methods detected ✓
- No large classes detected ✓
- No code duplication detected ✓
- No magic numbers detected ✓
- TODO comments: 0 ✓

### Imports: ✓ PASS
- No unused imports ✓
- No wildcard imports ✓
- Specific imports used ✓

### Complexity: ✓ LOW
- Cyclomatic complexity: Low (declarative wiring only)
- Cognitive complexity: Low (declarative code)

---

## Recommendations

### Must Fix (Blocking)
None.

### Should Fix (Non-blocking)
1. **Add integration test** for persistence calls
   - Verify create wiring works correctly
   - Verify update wiring works correctly
   - Verify delete wiring works correctly

### Nice to Have
1. **Document persistence mapping** in code comments
   - Which routine is called for each operation
   - Expected parameters and return values

### Approval Requirements
- [ ] Database administrator review (persistence changes)
- [ ] Integration tests added and passing
- [ ] Code review by tech lead

---

## Risk Assessment

**Overall risk**: LOW

**Rationale**:
- Changes are additive (no removals)
- Persistence routines already exist in database
- No breaking changes to API contracts
- Entity already in use, wiring only enhances it

**Mitigation**:
- Integration tests will catch any mapping errors
- DBA review ensures persistence routines are correct
- Rollback plan: Remove wiring (non-breaking)

---

## Validation Metadata

**Validator**: AI agent (SDD Framework v1.0.0)
**Validation time**: 2026-05-18T13:30:00Z
**Artifacts used**:
- constitution.md (generated: 2026-05-14)
- pattern-catalog.md (generated: 2026-05-14)
- protected-areas.md (generated: 2026-05-14)
- spec.md (created: 2026-05-15)

**Validation coverage**:
- Constitution: 4/4 principles checked
- Patterns: 4/4 relevant patterns checked
- Protected areas: 1/1 touched areas reviewed
- Spec: 100% scope validated

**Confidence**: HIGH
- All SDD artifacts up-to-date
- Spec exists and is detailed
- Diff is clean and focused

---

## Next Steps

1. ✅ Address recommendations (if any)
2. ✅ Obtain required approvals
3. ✅ Add integration tests
4. ✅ Open PR with this validation report attached
5. ✅ Update spec if extra changes are significant

**Estimated time to PR-ready**: 2-4 hours
```

### Step 10: Surface checkpoint

```
═══════════════════════════════════════════════════════
IMPLEMENTATION VALIDATION COMPLETE
═══════════════════════════════════════════════════════

Ticket: PROJ-123
Commit: 10ac297
Project: example-service

Overall Status: ⚠ PASS WITH WARNINGS

Constitution: 3/4 ✓
Patterns: 4/4 ✓
Protected areas: 1 touched (review required)
Spec: Scope matched ✓
Code quality: Good ✓

Critical issues: 0
Warnings: 1
Recommendations: 2

Report: validation-report-PROJ-123.md

Next: Address recommendations → Obtain approvals → Open PR

═══════════════════════════════════════════════════════
```

WAIT for user to review report before proceeding.

## Output Files

### validation-report-{ticket-id}.md
Relatório completo de validação (formato acima).

### validation-summary.json (opcional)
```json
{
  "ticket_id": "PROJ-123",
  "commit_hash": "10ac297",
  "project": "example-service",
  "validated_at": "2026-05-18T13:30:00Z",
  "overall_status": "PASS_WITH_WARNINGS",
  "scores": {
    "constitution_compliance": 0.75,
    "pattern_compliance": 1.0,
    "protected_areas_compliance": 1.0,
    "spec_compliance": 0.9,
    "code_quality": 0.95
  },
  "critical_issues": 0,
  "warnings": 1,
  "recommendations": 2,
  "approval_required": ["database_administrator"],
  "risk_level": "LOW"
}
```

## Error Handling

### Estrutura inválida
```
ERROR: Invalid structure
- Expected: workspace_apparent_commit_{hash}/diff_files/
- Found: None
- Action: Provide correct path to implementation workspace
```

### Artifacts SDD ausentes
```
WARNING: SDD artifacts not found
- Missing: docs/sdd/constitution.md
- Impact: Cannot validate constitution compliance
- Action: Run /bootstrap-brownfield first
- Validation: PARTIAL (only code quality checks)
```

### Spec não encontrada
```
INFO: Spec not found for ticket PROJ-123
- Path checked: docs/sdd/specs/PROJ-123/
- Impact: Cannot validate spec compliance
- Action: Validation continues without spec checks
- Status: PARTIAL
```

### Diff vazio
```
ERROR: Empty diff
- File: diff_files/commit_diff.txt
- Size: 0 bytes
- Action: Verify commit has changes
- Validation: ABORTED
```

## Rules

<rules>
  <rule severity="block">
    NEVER approve implementation with FORBIDDEN actions in protected areas. Always flag for human review.
  </rule>
  <rule severity="block">
    NEVER skip constitution validation. Even if spec doesn't exist, constitution is mandatory.
  </rule>
  <rule severity="warn">
    If spec exists but implementation has >20% extra changes, flag as significant deviation.
  </rule>
  <rule severity="warn">
    If protected area touched without approval flow documented, flag as WARNING.
  </rule>
  <rule severity="warn">
    If pattern deviation detected, check if it's documented in spec as intentional.
  </rule>
</rules>

## Integration with Other Workflows

### Before /validate-implementation
```bash
# 1. Implement ticket
# (manual or AI-assisted)

# 2. Commit changes
git commit -m "feat: PROJ-123 - wire canonical persistence pattern"

# 3. Extract diff (if using evaluation workspace)
./setup_evaluation.ps1 -REPO_NAME api -COMMIT_HASH 10ac297
```

### After /validate-implementation
```bash
# 4. Review validation report
cat validation-report-PROJ-123.md

# 5. Address recommendations
# (add tests, fix warnings, etc.)

# 6. Obtain approvals
# (DBA, security, compliance, etc.)

# 7. Open PR
git push origin feature/PROJ-123
# Attach validation-report-PROJ-123.md to PR description
```

## Customization

### Adjust validation strictness

**Strict mode** (compliance-critical projects):
- All warnings treated as failures
- Approval required for any protected area touch
- Spec required for all tickets

**Lenient mode** (pilot/experimental):
- Only critical issues block
- Warnings are informational
- Spec optional

### Add custom checks

```markdown
### Custom Check: File Headers
Verificar:
- Todos os arquivos novos têm header/copyright
- Header segue template corporativo
Status: ✓ PASS / ✗ FAIL
```

## Related Workflows

- `/bootstrap-brownfield` - Generate SDD artifacts (prerequisite)
- `/roadmap-create-spec` - Create spec from ticket (recommended before implementation)
- `/validate-spec-size` - Validate spec sizing (before implementation)
- `/roadmap-implement` - Implement following spec (alternative to manual)

## References

- Constitution: `docs/sdd/constitution.md`
- Patterns: `docs/sdd/pattern-catalog.md`
- Protected areas: `docs/sdd/protected-areas.md`
- Spec: `docs/sdd/specs/{ticket-id}/spec.md`
- Diff: `workspace_apparent_commit_{hash}/diff_files/commit_diff.txt`
