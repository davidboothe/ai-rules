#!/usr/bin/env bash
# Copy a profile's rules into another repository. One-time copy: the target owns the files afterward.
#
# Usage: scripts/install.sh <profile> <target-repo> [--dir <name>] [--swap <old>=<new>]...
#   --dir    folder for the rules inside the target, as a relative path (default: ai-rules)
#   --swap   replace one rule file with another, e.g. --swap tools/drizzle.md=tools/prisma.md
#   --help   show this text
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Prints the comment block above, however long it is.
usage() { awk 'NR > 1 { if (!/^#/) exit; sub(/^# ?/, ""); print }' "${BASH_SOURCE[0]}"; }
die() { echo "install.sh: $*" >&2; exit 1; }
exists() { [ -e "$1" ] || [ -L "$1" ]; }
# A path from the command line must stay inside the folder it is joined to.
check_rel() { case "/$2/" in //*|*/../*) die "$1 must be a relative path without '..': '$2'" ;; esac; }
# Replace every occurrence of $1 with $2 on stdin. Plain text, not a pattern, so any character is safe.
replace() {
  FROM="$1" TO="$2" awk 'BEGIN { from = ENVIRON["FROM"]; to = ENVIRON["TO"] }
    { out = ""; while ((i = index($0, from))) { out = out substr($0, 1, i - 1) to; $0 = substr($0, i + length(from)) }
      print out $0 }'
}

args=(); swaps=(); dir="ai-rules"
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --dir)  [ $# -ge 2 ] || die "--dir needs a value"; dir="${2%/}"; shift 2 ;;
    --swap) [ $# -ge 2 ] || die "--swap needs <old>=<new>"; swaps+=("$2"); shift 2 ;;
    -*) usage >&2; die "unknown option: $1" ;;
    *)  args+=("$1"); shift ;;
  esac
done
[ ${#args[@]} -eq 2 ] || { usage >&2; exit 1; }
profile="${args[0]}"; target="${args[1]}"

check_rel "--dir" "$dir"
profile_dir="$root/profiles/$profile"
case "$profile" in */*|.*) profile_dir="" ;; esac
[ -f "$profile_dir/rules.txt" ] || die "unknown profile: $profile (available: $(ls "$root/profiles" | tr '\n' ' '))"
[ -d "$target" ] || die "target is not a directory: $target"
! exists "$target/$dir" || die "$target/$dir already exists. Remove it or choose another --dir."

files="$(grep -v '^[[:space:]]*#' "$profile_dir/rules.txt" | grep -v '^[[:space:]]*$' || true)"
[ -n "$files" ] || die "profile $profile lists no rule files"
router="$(cat "$profile_dir/AGENTS.md")"
for swap in ${swaps[@]+"${swaps[@]}"}; do
  case "$swap" in *=*) old="${swap%%=*}"; new="${swap#*=}" ;; *) die "--swap needs <old>=<new>: '$swap'" ;; esac
  check_rel "--swap" "$old"; check_rel "--swap" "$new"
  printf '%s\n' "$files" | grep -qxF -- "$old" || die "--swap: $old is not in profile $profile"
  files="$(printf '%s\n' "$files" | while IFS= read -r f; do if [ "$f" = "$old" ]; then f="$new"; fi; printf '%s\n' "$f"; done)"
  router="$(printf '%s\n' "$router" | replace "\`ai-rules/$old\`" "\`ai-rules/$new\`")"
done
router="$(printf '%s\n' "$router" | replace "ai-rules/" "$dir/")"

# Build everything in a temporary folder inside the target and move it into place at the end,
# so a failure leaves nothing half-installed.
tmp="$(mktemp -d "$target/.ai-rules-install.XXXXXX")" || die "cannot write to $target"
trap 'rm -rf "$tmp"' EXIT
while IFS= read -r f; do
  check_rel "rule path" "$f"
  [ -f "$root/rules/$f" ] || die "missing rule file: rules/$f"
  mkdir -p "$tmp/rules/$(dirname "$f")"
  cp "$root/rules/$f" "$tmp/rules/$f"
done <<< "$files"

# Entry files: never overwrite what the target already has.
if exists "$target/AGENTS.md"; then
  agents="$dir/AGENTS.example.md"
  printf '%s\n' "$router" > "$tmp/rules/AGENTS.example.md"
else
  agents="AGENTS.md"
  printf '%s\n' "$router" > "$tmp/AGENTS.md"
fi
exists "$target/CLAUDE.md" || cp "$root/templates/CLAUDE.md" "$tmp/CLAUDE.md"

mkdir -p "$(dirname "$target/$dir")"
mv "$tmp/rules" "$target/$dir"
[ ! -f "$tmp/AGENTS.md" ] || mv "$tmp/AGENTS.md" "$target/AGENTS.md"
[ ! -f "$tmp/CLAUDE.md" ] || mv "$tmp/CLAUDE.md" "$target/CLAUDE.md"

printf '%s\n' "$files" | while IFS= read -r f; do printf '  %s/%s\n' "$dir" "$f"; done
[ "$agents" = "AGENTS.md" ] || echo "AGENTS.md already exists, so the router was written to $agents. Merge it into AGENTS.md."
echo "Installed profile '$profile' into $target/$dir. Next: fill in the placeholders in $agents."
