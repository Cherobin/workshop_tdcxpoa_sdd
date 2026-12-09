#!/usr/bin/env bash
# Usage: scan-neighbors.sh <phase> <current-ticket-id> [branch-pattern] [-o|--output-file <output-file>]
# phase: spec | plan | tasks | implement
# branch-pattern: optional, regex pattern to filter branches (e.g., "feature/", "PROJ-")
#                 if not provided, auto-detects branches with a ticket ID
# -o|--output-file: optional, if provided writes full output to file and prints summary to stdout
#                   if not provided, prints full output to stdout (may be truncated by tool)

set -eu

# Display usage if no arguments provided
if [ $# -lt 2 ]; then
  echo "Usage: $0 <phase> <current-ticket-id> [branch-pattern] [-o|--output-file <output-file>]"
  echo ""
  echo "Arguments:"
  echo "  phase           : spec | plan | tasks | implement"
  echo "  current-ticket-id : Current ticket ID (e.g., PROJ-123)"
  echo "  branch-pattern  : Optional regex to filter branches"
  echo "  -o|--output-file : Optional file path to write full output (avoids truncation)"
  echo ""
  echo "Example:"
  echo "  $0 spec PROJ-123"
  echo "  $0 spec PROJ-123 -o output.txt"
  echo "  $0 implement PROJ-123 \"feature/\" --output-file output.txt"
  exit 1
fi

PHASE="${1}"
CURRENT_ID="${2}"
BRANCH_PATTERN=""
OUTPUT_FILE=""

# Parse optional arguments
shift 2
while [[ $# -gt 0 ]]; do
  case "$1" in
    -o|--output-file)
      OUTPUT_FILE="$2"
      shift 2
      ;;
    *)
      # If not a flag, treat as branch pattern
      BRANCH_PATTERN="$1"
      shift
      ;;
  esac
done

# Try remote fetch first, but always scan local branches
if git fetch --prune --quiet origin 2>/dev/null; then
  USE_REMOTE=true
else
  echo "Warning: Could not access remote repository. Using local branches only."
  USE_REMOTE=false
fi

# Detect active branches - ALWAYS include local branches, also include remote if available
LOCAL_BRANCHES=$(git for-each-ref --format='%(refname:short)' refs/heads/ 2>/dev/null \
  | grep -v "^main$" \
  | grep -v "${CURRENT_ID}" \
  | grep -v "^fatal:" || true)

if [ "$USE_REMOTE" = true ]; then
  REMOTE_BRANCHES=$(git for-each-ref --format='%(refname:short)' refs/remotes/origin/ 2>/dev/null \
    | grep -v "^origin/main$" \
    | grep -v "${CURRENT_ID}" \
    | sed 's|^origin/||' \
    | grep -v "^fatal:" || true)
  # Combine local and remote, deduplicate
  # Local branches are prioritized - add local first, then remote (deduplication keeps first occurrence)
  ACTIVE=$(echo -e "$LOCAL_BRANCHES\n$REMOTE_BRANCHES" | sort -u)
else
  ACTIVE="$LOCAL_BRANCHES"
fi

# Apply branch pattern filter if provided
if [ -n "$BRANCH_PATTERN" ]; then
  ACTIVE=$(echo "$ACTIVE" | grep -E "${BRANCH_PATTERN}" || true)
fi

if [ -z "$ACTIVE" ]; then
  echo "NEIGHBORS_COUNT=0"
  if [ -n "$BRANCH_PATTERN" ]; then
    echo "No active branches with pattern '${BRANCH_PATTERN}' other than current."
  else
    echo "No active branches with ticket-ID other than current."
  fi
  exit 0
fi

# Initialize output handling
OUTPUT=""
SPECS_FOUND=""
CONFLICTS=""  # Track conflicts detected
CONFLICT_REPORT=""  # Track conflict report

COUNT=0
for BRANCH in $ACTIVE; do
  # Extract ticket-ID from branch name (works with multiple patterns)
  ticket_ID=$(echo "$BRANCH" | grep -oE '[A-Z]+-[0-9]+' | head -1 || echo "UNKNOWN")

  # Determine branch ref: prefer remote if available, otherwise use local
  if [ "$USE_REMOTE" = true ] && git show-ref --verify --quiet "refs/remotes/origin/$BRANCH" 2>/dev/null; then
    BRANCH_REF="origin/$BRANCH"
  else
    BRANCH_REF="$BRANCH"
  fi

  AUTHOR=$(git log -1 --format='%an' "$BRANCH_REF" 2>/dev/null || echo "?")
  LAST_COMMIT=$(git log -1 --format='%ar' "$BRANCH_REF" 2>/dev/null || echo "?")
  COUNT=$((COUNT+1))

  BRANCH_OUTPUT="=== BRANCH: $BRANCH | ticket: $ticket_ID | author: $AUTHOR | last commit: $LAST_COMMIT ==="

  CONTENT=""
  MODIFIED_FILES=""  # Track files modified by this spec
  case "$PHASE" in
    spec)
      # Conceptual overlap → read spec.md from neighbor
      CONTENT=$(git show "$BRANCH_REF:docs/sdd/specs/$ticket_ID/spec.md" 2>/dev/null || true)
      if [ -n "$CONTENT" ]; then
        SPECS_FOUND="$SPECS_FOUND$ticket_ID ($BRANCH) "
        # Extract modified files from Delta Analysis section
        # Simple approach: extract Java file names that appear in the MODIFIED section
        MODIFIED_FILES=$(echo "$CONTENT" | sed -n '/### MODIFIED/,/```/p' | grep -oE '\b[A-Z][a-zA-Z]+\.java\b' | sort -u)
      fi
      ;;
    plan)
      # File overlap → read plan.md
      CONTENT=$(git show "$BRANCH_REF:docs/sdd/specs/$ticket_ID/plan.md" 2>/dev/null || true)
      if [ -n "$CONTENT" ]; then
        SPECS_FOUND="$SPECS_FOUND$ticket_ID ($BRANCH) "
      fi
      ;;
    tasks)
      CONTENT=$(git show "$BRANCH_REF:docs/sdd/specs/$ticket_ID/tasks.md" 2>/dev/null || true)
      if [ -n "$CONTENT" ]; then
        SPECS_FOUND="$SPECS_FOUND$ticket_ID ($BRANCH) "
      fi
      ;;
    implement)
      # Here concrete files matter: list what neighbor has already changed
      if [ "$USE_REMOTE" = true ]; then
        CONTENT=$(git diff --name-only "origin/main...origin/$BRANCH" 2>/dev/null || true)
      else
        CONTENT=$(git diff --name-only "main...$BRANCH" 2>/dev/null || true)
      fi
      if [ -n "$CONTENT" ]; then
        SPECS_FOUND="$SPECS_FOUND$ticket_ID ($BRANCH) "
      fi
      ;;
  esac

  if [ -n "$CONTENT" ]; then
    OUTPUT="$OUTPUT$BRANCH_OUTPUT"$'\n'
    OUTPUT="$OUTPUT$CONTENT"$'\n'
    OUTPUT="$OUTPUT"$'\n'
    # Track modified files for conflict detection
    if [ -n "$MODIFIED_FILES" ]; then
      CONFLICTS="$CONFLICTS$BRANCH|$ticket_ID|$MODIFIED_FILES"$'\n'
      # Debug: log extracted files
      # echo "DEBUG: $BRANCH extracted files: $MODIFIED_FILES" >&2
    fi
  else
    OUTPUT="$OUTPUT$BRANCH_OUTPUT"$'\n'
    OUTPUT="$OUTPUT(No $PHASE.md found in this branch)"$'\n'
    OUTPUT="$OUTPUT"$'\n'
  fi
done

# Conflict detection - compare modified files across specs
if [ -n "$CONFLICTS" ]; then
  # Simple approach: collect all files and count occurrences
  ALL_FILES=$(echo "$CONFLICTS" | cut -d'|' -f3 | tr ' ' '\n' | sort | uniq -c | sort -rn)

  # Find files modified by multiple branches (count > 1)
  CONFLICT_REPORT=""
  while IFS= read -r count_file; do
    count=$(echo "$count_file" | awk '{print $1}')
    file=$(echo "$count_file" | awk '{print $2}')
    if [ "$count" -gt 1 ] && [ -n "$file" ]; then
      # Find which branches modify this file
      BRANCHES=$(echo "$CONFLICTS" | grep "$file" | cut -d'|' -f1,2 | sed 's/|/ (/g' | sed 's/$/)/' | tr '\n' ', ' | sed 's/,$//')
      CONFLICT_REPORT="$CONFLICT_REPORT CONFLICT: File '$file' modified by multiple branches: $BRANCHES"$'\n'
    fi
  done <<< "$ALL_FILES"
fi

# Output handling
if [ -n "$OUTPUT_FILE" ]; then
  # Write full output to file
  echo "$OUTPUT" > "$OUTPUT_FILE"
  echo "Full output written to: $OUTPUT_FILE"
  echo "NEIGHBORS_COUNT=$COUNT"
  if [ -n "$SPECS_FOUND" ]; then
    SPEC_COUNT=$(echo "$SPECS_FOUND" | wc -w)
    echo "Specs found: $SPEC_COUNT"
    for spec in $SPECS_FOUND; do
      echo "  - $spec"
    done
  else
    echo "Specs found: 0"
  fi
  if [ -n "$CONFLICT_REPORT" ]; then
    CONFLICT_COUNT=$(echo "$CONFLICT_REPORT" | grep -c "CONFLICT" || true)
    echo "CONFLICTS DETECTED: $CONFLICT_COUNT"
    echo "$CONFLICT_REPORT" | while IFS= read -r line; do
      echo "  - $line"
    done
  fi
else
  # Print to stdout (may be truncated by tool)
  echo "$OUTPUT"
  echo "NEIGHBORS_COUNT=$COUNT"
  if [ -n "$CONFLICT_REPORT" ]; then
    echo ""
    echo "=== CONFLICTS DETECTED ==="
    echo "$CONFLICT_REPORT"
  fi
fi