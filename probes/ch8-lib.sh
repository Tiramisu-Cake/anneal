# Copyright 2026 The Fuchsia Authors
#
# Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
# <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
# license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
# This file may not be copied, modified, or distributed except according to
# those terms.

# Shared helper for the `probes/ch8-*` construct probes. Sourced (never
# executed) by each `probe.sh`, which runs from its own probe directory.
#
# A probe asks where Anneal admits or refuses one Rust construct; it does not
# prove anything. Each case runs
#
#   cargo anneal verify --manifest-path <pkg>/Cargo.toml --proof-dir <dir> \
#     --allow-sorry-in-proof --receipt-out <tmp> --artifacts <tmp> -v <flags>
#
# with a stub `Spec.lean` (`safety`/`property` are `True`) and a `sorry`
# proof. The stages are read from the output and the receipt:
#
# - capture refusal: receipt `phase` is `capture` (or earlier);
# - capture accepted, Profile v1/v2: the run continues to Lean elaboration
#   and, with the `sorry` proof, ends `tainted_selected_unit_verified`;
# - capture accepted, Profile v3 (`--experimental-tree-borrows`): the Cargo
#   shortcut never sets `spec_closure`, so the run stops after capture with
#   `unsupported_profile` (trusted/cargo-anneal/src/verify.rs, `root_theorem`).
#
# Evaluation-time faults (`.unsupported` inside the semantics) are not
# observable this way; a `sorry` proof never evaluates the body.


# Print the receipt and capture facts that locate the stage of a verdict.
ch8_report() {
  local receipt="$1" capture="$2"
  python3 -I - "$receipt" "$capture" <<'PY'
import json, sys
receipt, capture = sys.argv[1], sys.argv[2]
try:
    with open(receipt) as f:
        r = json.load(f)
    for key in ("status", "phase", "reason", "detail", "hint",
                "taint_reasons", "experimental", "candidate_features",
                "sorry_declarations"):
        if key in r:
            print(f"receipt.{key}: {json.dumps(r[key])}")
    for a in r.get("assumptions", []) or []:
        print(f"receipt.assumption: {json.dumps(a)[:400]}")
except FileNotFoundError:
    print("receipt: none written")
except Exception as e:  # malformed receipt is itself a finding
    print(f"receipt: unreadable ({e})")
try:
    with open(capture) as f:
        c = json.load(f)
    prog = c.get("program", {})
    print(f"capture.mir_profile_version: {prog.get('mir_profile_version')}")
    sel = c.get("selected")
    if sel is not None:
        print(f"capture.selected: {json.dumps(sel)[:600]}")
    bodies = prog.get("bodies")
    if isinstance(bodies, list):
        names = []
        for b in bodies:
            if isinstance(b, dict):
                names.append(b.get("identity") or b.get("name") or "?")
        print(f"capture.bodies: {json.dumps(names)[:800]}")
except FileNotFoundError:
    print("capture: no capture.json retained")
except Exception as e:
    print(f"capture: unreadable ({e})")
PY
}

CH8_STUBS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/ch8-stubs"
declare -A ch8_rc=()
declare -A ch8_line=()
ch8_order=()

# Read one top-level receipt field (or "-").
ch8_field() {
  python3 -I -c 'import json,sys
try: v=json.load(open(sys.argv[1])).get(sys.argv[2],"-")
except Exception: v="-"
print(str(v).replace("\n"," ")[:200])' "$1" "$2"
}

# Usage: ch8_case LABEL MANIFEST PROOF_DIR [verify flags...]
#
# PROOF_DIR is "$CH8_STUBS/v1", "$CH8_STUBS/v2" or a probe-local directory.
# If a run with a stub fails after capture produced the other profile, the
# case is rerun once with the matching stub.
ch8_case() {
  local label="$1" manifest="$2" proof="$3"
  shift 3
  local tmp rc start end profile phase status detail want=""
  tmp="$(mktemp -d)"
  echo
  echo "=================== CASE $label"
  echo "+ cargo anneal verify --manifest-path $manifest --proof-dir $proof" \
    "--allow-sorry-in-proof --receipt-out <tmp>/receipt.json" \
    "--artifacts <tmp>/art -v $*"
  start=$(date +%s)
  cargo anneal verify --manifest-path "$manifest" --proof-dir "$proof" \
    --allow-sorry-in-proof --receipt-out "$tmp/receipt.json" \
    --artifacts "$tmp/art" -v "$@"
  rc=$?
  end=$(date +%s)
  echo "--- CASE $label: exit $rc in $((end - start)) s"
  ch8_report "$tmp/receipt.json" "$tmp/art/capture/capture.json"
  profile="$(python3 -I -c 'import json,sys
try: print(json.load(open(sys.argv[1]))["program"]["mir_profile_version"])
except Exception: print("-")' "$tmp/art/capture/capture.json")"
  phase="$(ch8_field "$tmp/receipt.json" phase)"
  status="$(ch8_field "$tmp/receipt.json" status)"
  detail="$(ch8_field "$tmp/receipt.json" detail)"
  rm -rf "$tmp"
  if [ "$rc" -ne 0 ] && [ -z "${CH8_RESTUBBED:-}" ]; then
    if [ "$profile" = "1" ] && [ "$proof" = "$CH8_STUBS/v2" ]; then
      want="$CH8_STUBS/v1"
    elif [ "$profile" = "2" ] && [ "$proof" = "$CH8_STUBS/v1" ]; then
      want="$CH8_STUBS/v2"
    fi
  fi
  if [ -n "$want" ]; then
    echo "--- CASE $label: captured Profile $profile; rerun with $want"
    CH8_RESTUBBED=1 ch8_case "$label" "$manifest" "$want" "$@"
    return $?
  fi
  if [ -z "${ch8_rc[$label]+x}" ]; then
    ch8_order+=("$label")
  fi
  ch8_rc[$label]=$rc
  ch8_line[$label]="CASE-RESULT $label exit=$rc profile=$profile"
  ch8_line[$label]+=" phase=$phase status=$status detail=$detail"
  return "$rc"
}

# Usage: ch8_finish MAIN_LABEL
#
# Print one line per case with the main case last, and exit with the main
# case's code.
ch8_finish() {
  local main="$1" label
  echo
  echo "=================== SUMMARY"
  for label in "${ch8_order[@]}"; do
    [ "$label" = "$main" ] || echo "${ch8_line[$label]}"
  done
  echo "${ch8_line[$main]:-CASE-RESULT $main missing}"
  exit "${ch8_rc[$main]:-2}"
}
