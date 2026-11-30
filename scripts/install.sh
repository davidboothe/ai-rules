#!/usr/bin/env bash
# Copy a profile's rules into another repository. One-time copy: the target owns the files afterward.
#
# Usage: scripts/install.sh <profile> <target-repo> [--dir <name>] [--swap <old>=<new>]...
#   --dir   folder name for the rules inside the target (default: ai-rules)
#   --swap  replace one rule file with another, e.g. --swap tools/drizzle.md=tools/prisma.md
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

usage() { sed -n '2,7p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 1; }

[ $# -ge 2 ] || usage
profile="$1"; target="$2"; shift 2
dir="ai-rules"
swaps=()
while [ $# -gt 0 ]; do
  case "$1" in
    --dir)  dir="${2:?--dir needs a value}"; shift 2 ;;
    --swap) swaps+=("${2:?--swap needs old=new}"); shift 2 ;;
    *) usage ;;
  esac
done

profile_dir="$root/profiles/$profile"
[ -f "$profile_dir/rules.txt" ] || { echo "Unknown profile: $profile (available: $(ls "$root/profiles" | tr '\n' ' '))" >&2; exit 1; }
[ -d "$target" ] || { echo "Target is not a directory: $target" >&2; exit 1; }
[ ! -e "$target/$dir" ] || { echo "$target/$dir already exists. Remove it or choose another --dir." >&2; exit 1; }

files="$(grep -v '^\s*#' "$profile_dir/rules.txt" | grep -v '^\s*$')"
for swap in ${swaps[@]+"${swaps[@]}"}; do
  old="${swap%%=*}"; new="${swap#*=}"
  echo "$files" | grep -qxF "$old" || { echo "--swap: $old is not in profile $profile" >&2; exit 1; }
  files="$(echo "$files" | sed "s|^$old\$|$new|")"
done

# Check everything exists before writing anything.
while IFS= read -r f; do
  [ -f "$root/rules/$f" ] || { echo "Missing rule file: rules/$f" >&2; exit 1; }
done <<< "$files"

while IFS= read -r f; do
  mkdir -p "$target/$dir/$(dirname "$f")"
  cp "$root/rules/$f" "$target/$dir/$f"
  echo "  $dir/$f"
done <<< "$files"

# Entry files: never overwrite what the target already has.
agents_out="$target/AGENTS.md"
if [ -e "$agents_out" ]; then
  agents_out="$target/$dir/AGENTS.example.md"
  echo "AGENTS.md exists; wrote the router to $dir/AGENTS.example.md for you to merge."
fi
router="$(sed "s|ai-rules/|$dir/|g" "$profile_dir/AGENTS.md")"
for swap in ${swaps[@]+"${swaps[@]}"}; do
  router="$(echo "$router" | sed "s|$dir/${swap%%=*}|$dir/${swap#*=}|g")"
done
echo "$router" > "$agents_out"

if [ ! -e "$target/CLAUDE.md" ]; then
  cp "$root/templates/CLAUDE.md" "$target/CLAUDE.md"
fi

echo "Installed profile '$profile' into $target/$dir. Next: fill in the placeholders in AGENTS.md."
