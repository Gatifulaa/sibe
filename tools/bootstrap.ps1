param(
    [string]$Bootstrap = ".\sibe-0.1.1.exe",
    [string]$IntermediateSha = "899bfb7c4460260165206e4b0461967fb27a7ddd",
    [string]$IntermediateOut = "",
    [string]$Stage1Out = "",
    [string]$Stage1Target = "",
    [string]$Stage1LlvmHome = "",
    [switch]$SkipCheck
)

$ErrorActionPreference = "Stop"

if (!(Test-Path $Bootstrap)) {
    throw "Bootstrap compiler not found: $Bootstrap (download v0.1.1 from GitHub Releases)"
}

$BootstrapAbs = (Resolve-Path $Bootstrap).Path
$Root = (Resolve-Path ".").Path
$Wt = Join-Path $Root "intermediate-src"
if ([string]::IsNullOrEmpty($IntermediateOut)) { $IntermediateOut = Join-Path $Root "sibe-intermediate.exe" }
if ([string]::IsNullOrEmpty($Stage1Out)) { $Stage1Out = Join-Path $Root "sibe-stage1.exe" }

git worktree add --detach $Wt $IntermediateSha
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

try {
    $env:SIBE_STD = Join-Path $Wt "std"
    Push-Location (Join-Path $Wt "compiler")
    try {
        & $BootstrapAbs build . --verify-ir --no-cache -o $IntermediateOut
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    } finally {
        Pop-Location
    }

    $env:SIBE_STD = Join-Path $Root "std"
    if (![string]::IsNullOrEmpty($Stage1LlvmHome)) {
        $env:LLVM_HOME = $Stage1LlvmHome
        $env:PATH = "$(Join-Path $Stage1LlvmHome 'bin');$env:PATH"
    }
    Push-Location (Join-Path $Root "compiler")
    try {
        if ([string]::IsNullOrEmpty($Stage1Target)) {
            & $IntermediateOut build . --verify-ir --no-cache -o $Stage1Out
        } else {
            & $IntermediateOut build . --target $Stage1Target --verify-ir --no-cache -o $Stage1Out
        }
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
        if (!$SkipCheck) {
            & $Stage1Out check .
            if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
        }
    } finally {
        Pop-Location
    }
} finally {
    git worktree remove --force $Wt | Out-Null
}
