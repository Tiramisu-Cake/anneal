# Copyright 2026 The Fuchsia Authors
#
# Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
# <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
# license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
# This file may not be copied, modified, or distributed except according to
# those terms.

# Shared helper for the `probes/t1-*` capture-triage probes. Sourced (never
# executed) by each `probe.sh`, which runs from its own probe directory.
#
# Each probe re-runs the minimal example of one open capture issue on the
# installed toolchain, in the reporter's command form, and records the phase
# and message of the verdict. It proves nothing.
#
# - `t1_capture` runs the installed `anneal-rustc-capture capture` directly.
#   The driver prints one JSON status line (`captured` or `unsupported`).
# - `t1_verify` runs `cargo anneal verify --request` and reads the receipt.
#   With the scaffold proof a captured body fails later, in a Lean phase;
#   the receipt `phase` tells the two apart.

T1_SYSROOT="$(rustc --print sysroot)"
# The bundle keeps the driver at `<root>/bin`, next to `<root>/rust`.
T1_DRIVER="$(cd "$T1_SYSROOT/.." && pwd)/bin/anneal-rustc-capture"
T1_SCAFFOLD="${GITHUB_WORKSPACE:-$(cd ../.. && pwd)}/trusted/cargo-anneal/assets/scalar"
declare -A t1_rc=()
declare -A t1_line=()
t1_order=()

echo "rustc: $(rustc --version)"
echo "sysroot: $T1_SYSROOT"
echo "driver: $T1_DRIVER"
ls -l "$T1_DRIVER" || echo "driver: missing"
echo "cargo-anneal: $(cargo anneal --version 2>&1)"

# Usage: t1_workdir FILE...
#
# Copy the named probe files into a fresh directory and print its path.
t1_workdir() {
  local dir
  dir="$(mktemp -d)"
  cp -- "$@" "$dir"/
  printf '%s\n' "$dir"
}

t1_record() {
  local label="$1" rc="$2" line="$3"
  if [ -z "${t1_rc[$label]+x}" ]; then
    t1_order+=("$label")
  fi
  t1_rc[$label]=$rc
  t1_line[$label]="CASE-RESULT $label exit=$rc $line"
}

# Usage: t1_capture LABEL OUT_DIR [capture flags...]
#
# Run from the current directory, with `--sysroot` and `LD_LIBRARY_PATH` of
# the installed toolchain. OUT_DIR must not exist.
t1_capture() {
  local label="$1" out="$2" log rc summary
  shift 2
  log="$(mktemp)"
  echo
  echo "=================== CASE $label"
  echo "+ (cd $PWD) LD_LIBRARY_PATH=\$SYSROOT/lib anneal-rustc-capture capture" \
    "--sysroot \$SYSROOT $* --out-dir $out"
  LD_LIBRARY_PATH="$T1_SYSROOT/lib" "$T1_DRIVER" capture \
    --sysroot "$T1_SYSROOT" "$@" --out-dir "$out" > "$log" 2>&1
  rc=$?
  cat "$log"
  echo "--- CASE $label: exit $rc"
  summary="$(python3 -I - "$log" "$out" <<'PY'
import json, os, sys
log, out = sys.argv[1], sys.argv[2]
status = None
for line in open(log, errors="replace"):
    line = line.strip()
    if line.startswith("{"):
        try:
            status = json.loads(line)
        except ValueError:
            pass
parts = []
if status is None:
    parts.append("status=- (no JSON status line)")
else:
    parts.append(f"status={status.get('status')}")
    for u in status.get("unsupported") or []:
        parts.append(f"unsupported[{u.get('path')}]={u.get('reason')}")
    if status.get("status") != "captured":
        parts.append(f"diagnostics={json.dumps(status.get('diagnostics'))}")
profile = "-"
try:
    with open(os.path.join(out, "capture.json")) as f:
        profile = json.load(f)["program"]["mir_profile_version"]
except Exception:
    pass
parts.append(f"profile={profile}")
print(" ".join(parts).replace("\n", " ")[:900])
PY
)"
  rm -f "$log"
  echo "--- CASE $label: $summary"
  t1_record "$label" "$rc" "$summary"
  return "$rc"
}

# Usage: t1_verify LABEL REQUEST
#
# Run `cargo anneal verify --request REQUEST --receipt-out <tmp>` from the
# current directory and report the receipt.
t1_verify() {
  local label="$1" request="$2" receipt rc summary
  receipt="$(mktemp -d)/receipt.json"
  echo
  echo "=================== CASE $label"
  echo "+ (cd $PWD) cargo anneal verify --request $request" \
    "--receipt-out <tmp>/receipt.json"
  cargo anneal verify --request "$request" --receipt-out "$receipt"
  rc=$?
  echo "--- CASE $label: exit $rc"
  summary="$(python3 -I - "$receipt" <<'PY'
import json, sys
try:
    with open(sys.argv[1]) as f:
        r = json.load(f)
except Exception as e:
    print(f"receipt=- ({e})")
    sys.exit()
parts = [f"status={r.get('status')}", f"phase={r.get('phase')}"]
detail = r.get("detail")
try:
    d = json.loads(detail)
    for u in d.get("unsupported") or []:
        parts.append(f"unsupported[{u.get('path')}]={u.get('reason')}")
    if not d.get("unsupported"):
        parts.append(f"detail={json.dumps(d)[:400]}")
except Exception:
    parts.append(f"detail={str(detail)[:400]}")
print(" ".join(parts).replace("\n", " ")[:900])
PY
)"
  rm -rf "$(dirname "$receipt")"
  echo "--- CASE $label: $summary"
  t1_record "$label" "$rc" "$summary"
  return "$rc"
}

# Usage: t1_finish MAIN_LABEL
#
# Print one line per case with the main case last, and exit with the main
# case's code.
t1_finish() {
  local main="$1" label
  echo
  echo "=================== SUMMARY"
  for label in "${t1_order[@]}"; do
    [ "$label" = "$main" ] || echo "${t1_line[$label]}"
  done
  echo "${t1_line[$main]:-CASE-RESULT $main missing}"
  exit "${t1_rc[$main]:-2}"
}
