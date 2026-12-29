param(
    [string]$Bootstrap = ".\sibe-0.1.1.exe",
    [string]$IntermediateSha = "899bfb7c4460260165206e4b0461967fb27a7ddd"
)

$ErrorActionPreference = "Stop"

if (!(Test-Path $Bootstrap)) {
    throw "Bootstrap compiler not found: $Bootstrap (download v0.1.1 from GitHub Releases)"
}

$BootstrapAbs = (Resolve-Path $Bootstrap).Path
$Root = (Resolve-Path ".").Path
$Wt = Join-Path $Root "intermediate-src"

git worktree add --detach $Wt $IntermediateSha
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

try {
    $env:SIBE_STD = Join-Path $Wt "std"
    Push-Location (Join-Path $Wt "compiler")
    try {
        & $BootstrapAbs build . --verify-ir --no-cache -o (Join-Path $Root "sibe-intermediate.exe")
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    } finally {
        Pop-Location
    }

    $env:SIBE_STD = Join-Path $Root "std"
    Push-Location (Join-Path $Root "compiler")
    try {
        & (Join-Path $Root "sibe-intermediate.exe") build . --verify-ir --no-cache -o (Join-Path $Root "sibe-stage1.exe")
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
        & (Join-Path $Root "sibe-stage1.exe") check .
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    } finally {
        Pop-Location
    }
} finally {
    git worktree remove --force $Wt | Out-Null
}
