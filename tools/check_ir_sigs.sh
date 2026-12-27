#!/bin/sh
# Verify every LLVM IR call to @__sibe_* matches its define parameter types.
set -eu
FILE="${1:?usage: check_ir_sigs.sh <file.ll>}"
awk '
function trim(s) {
    gsub(/^[ \t]+|[ \t]+$/, "", s)
    return s
}
function norm_params(s,   n, i, parts, tok, out) {
    s = trim(s)
    if (s == "") return ""
    n = split(s, parts, ",")
    out = ""
    for (i = 1; i <= n; i++) {
        tok = trim(parts[i])
        gsub(/^(noundef|nonnull|zeroext|signext|inreg)[ \t]+/, "", tok)
        sub(/[ \t]+.*$/, "", tok)
        if (tok ~ /\*$/) tok = "ptr"
        out = (out == "" ? tok : out "," tok)
    }
    return out
}
/^[ \t]*define[ \t].*@__sibe_[A-Za-z0-9_]+\(/ {
    line = $0
    sub(/^.*@__sibe_/, "@__sibe_", line)
    name = line; sub(/\(.*/, "", name)
    params = line; sub(/^[^(]*\(/, "", params); sub(/\).*/, "", params)
    defs[name] = norm_params(params)
    ndefs++
}
/(^|[^A-Za-z0-9_])call[ \t].*@__sibe_[A-Za-z0-9_]+\(/ {
    line = $0
    sub(/^.*@__sibe_/, "@__sibe_", line)
    name = line; sub(/\(.*/, "", name)
    args = line; sub(/^[^(]*\(/, "", args); sub(/\).*/, "", args)
    if (name in defs) {
        got = norm_params(args)
        ncalls++
        if (got != defs[name]) {
            printf "FAIL %s:%d: %s expected (%s), got (%s)\n", FILENAME, NR, name, defs[name], got > "/dev/stderr"
            errs++
        }
    }
}
END {
    if (errs > 0) {
        printf "FAIL: %d mismatch(es) across %d calls (%d defs)\n", errs, ncalls, ndefs > "/dev/stderr"
        exit 1
    }
    printf "OK: %d calls match %d @__sibe_* definitions\n", ncalls, ndefs
}
' "$FILE"
