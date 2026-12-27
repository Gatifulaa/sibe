#!/bin/sh
# Verify every LLVM IR call to @__sibe_* and declared extern "C" functions matches its signature.
# Fails if zero calls are checked or if any parameter type differs.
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
        gsub(/^(noundef|nonnull|zeroext|signext|inreg|nocapture|readonly|writeonly|readnone)[ \t]+/, "", tok)
        sub(/[ \t]+.*$/, "", tok)
        if (tok ~ /\*$/) tok = "ptr"
        out = (out == "" ? tok : out "," tok)
    }
    return out
}
/^[ \t]*(define|declare)[ \t].*@[A-Za-z_][A-Za-z0-9_.]*\(/ {
    is_def = ($0 ~ /^[ \t]*define[ \t]/)
    line = $0
    sub(/^.*@/, "@", line)
    name = line; sub(/\(.*/, "", name)
    params = line; sub(/^[^(]*\(/, "", params); sub(/\).*/, "", params)
    if (index(params, "...") > 0) next
    if (is_def || !(name in defs)) {
        defs[name] = norm_params(params)
        if (is_def) ndefs++
        else ndecls++
    }
}
/(^|[^A-Za-z0-9_])call[ \t].*@[A-Za-z_][A-Za-z0-9_.]*\(/ {
    line = $0
    if (index(line, " asm ") > 0) next
    sub(/^.*@/, "@", line)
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
    if (ncalls == 0) {
        printf "FAIL: 0 calls checked in %s\n", FILENAME > "/dev/stderr"
        exit 1
    }
    if (errs > 0) {
        printf "FAIL: %d mismatch(es) across %d calls (%d defs, %d decls)\n", errs, ncalls, ndefs, ndecls > "/dev/stderr"
        exit 1
    }
    printf "OK: %d calls match %d defs and %d decls\n", ncalls, ndefs, ndecls
}
' "$FILE"
