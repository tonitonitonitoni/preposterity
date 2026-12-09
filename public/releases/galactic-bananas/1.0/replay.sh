#!/bin/sh
set -eu

cd "$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
export LC_ALL=C
lake_bin=${LAKE:-lake}
out=$PWD/.lake/replay
mkdir -p "$out"

# Check the public library entry point and dependency resolution through Lake.
"$lake_bin" build > "$out/lake-build.log" 2>&1 || {
  cat "$out/lake-build.log"
  exit 1
}
cat "$out/lake-build.log"

# Force fresh elaboration of every owned source module at trust zero.
scratch=$(mktemp -d "${TMPDIR:-/tmp}/galactic-bananas.XXXXXX")
trap 'rm -rf "$scratch"' EXIT HUP INT TERM
"$lake_bin" env sh -eu -c '
  scratch=$1
  out=$2
  export LEAN_PATH="$scratch${LEAN_PATH:+:$LEAN_PATH}"
  mkdir -p "$scratch/GalacticBananas"
  lean --version
  lake --version
  for module in Recursion Bills Exhibits Cake Gobel Parking Zeno Restaurant; do
    echo "Elaborating GalacticBananas.$module at trust zero"
    lean -t0 -DwarningAsError=true -o "$scratch/GalacticBananas/$module.olean" \
      "GalacticBananas/$module.lean"
  done
  lean -t0 -DwarningAsError=true -o "$scratch/GalacticBananas.olean" GalacticBananas.lean
  lean -t0 -DwarningAsError=true evidence/Audit.lean > "$out/audit.log"
  quote=$(printf "\047")
  sed -n "s/^$quote\(GalacticBananas[^$quote]*\)$quote .*/\1/p" "$out/audit.log" > "$scratch/audited.txt"
  diff evidence/targets.txt "$scratch/audited.txt"
  sed -n "s/^.*depends on axioms: \[\(.*\)\]$/\1/p" "$out/audit.log" |
    tr ", " "\n\n" | sed "/^$/d" | sort -u > "$out/axioms.txt"
  if grep -Ev "^(propext|Classical\.choice|Quot\.sound)$" "$out/axioms.txt"; then
    echo "Unexpected transitive axiom" >&2
    exit 1
  fi
  for module in Recursion Bills Exhibits Cake Gobel Parking Zeno Restaurant; do
    leanchecker --verbose "GalacticBananas.$module"
  done
  echo "Exporting the selected conclusions and their dependencies"
  xargs leanexport GalacticBananas -- < evidence/targets.txt > "$out/proofs.ndjson"
  cd "$out"
  shasum -a 256 proofs.ndjson
  wc -l -c proofs.ndjson
  echo "Replaying the selected export from an empty Lean kernel environment"
  leanchecker --from-export proofs.ndjson
' replay "$scratch" "$out" > "$out/lean-replay.log" 2>&1 || {
  cat "$out/lean-replay.log"
  exit 1
}
cat "$out/lean-replay.log"

if [ "${1:-}" = "--external" ]; then
  "$lake_bin" env nanoda_bin --help > "$scratch/nanoda-help"
  head -n 1 "$scratch/nanoda-help"
  "$lake_bin" env nanoda_bin evidence/nanoda.json < "$out/proofs.ndjson" \
    > "$out/nanoda.log" 2>&1 || {
    cat "$out/nanoda.log"
    exit 1
  }
  cat "$out/nanoda.log"
fi
