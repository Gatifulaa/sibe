param(
    [string]$Bootstrap = ".\sibe-0.1.1.exe",
    [string]$IntermediateOut = "",
    [string]$S3aOut = "",
    [string]$S5Out = "",
    [string]$S6Out = "",
    [string]$S6bOut = "",
    [string]$Stage1Out = "",
    [string]$Stage1Target = "",
    [string]$Stage1LlvmHome = "",
    [switch]$SkipCheck
)

$ErrorActionPreference = "Stop"

$Root = (Resolve-Path ".").Path
$EnvFile = Join-Path $Root "tools\bootstrap.env"
if (!(Test-Path $EnvFile)) {
    throw "Missing tools\bootstrap.env"
}

$BootstrapVars = @{}
foreach ($line in Get-Content $EnvFile) {
    $trim = $line.Trim()
    if ($trim.Length -eq 0 -or $trim.StartsWith("#")) { continue }
    $idx = $trim.IndexOf("=")
    if ($idx -gt 0) {
        $k = $trim.Substring(0, $idx).Trim()
        $v = $trim.Substring($idx + 1).Trim()
        $BootstrapVars[$k] = $v
    }
}
$IntermediateSha = $BootstrapVars["INTERMEDIATE_SHA"]
$S3aSha = $BootstrapVars["S3A_SHA"]
$S5Sha = $BootstrapVars["S5_SHA"]
$S6Sha = $BootstrapVars["S6_SHA"]
$S6bSha = $BootstrapVars["S6B_SHA"]
if ([string]::IsNullOrEmpty($IntermediateSha) -or [string]::IsNullOrEmpty($S3aSha) -or [string]::IsNullOrEmpty($S5Sha) -or [string]::IsNullOrEmpty($S6Sha) -or [string]::IsNullOrEmpty($S6bSha)) {
    throw "tools\bootstrap.env must define INTERMEDIATE_SHA, S3A_SHA, S5_SHA, S6_SHA, and S6B_SHA"
}

if (!(Test-Path $Bootstrap)) {
    throw "Bootstrap compiler not found: $Bootstrap (download v0.1.1 from GitHub Releases)"
}

$BootstrapAbs = (Resolve-Path $Bootstrap).Path
$WtInt = Join-Path $Root "intermediate-src"
$WtS3a = Join-Path $Root "s3a-src"
$WtS5 = Join-Path $Root "s5-src"
$WtS6 = Join-Path $Root "s6-src"
$WtS6b = Join-Path $Root "s6b-src"
if ([string]::IsNullOrEmpty($IntermediateOut)) { $IntermediateOut = Join-Path $Root "sibe-intermediate.exe" }
if ([string]::IsNullOrEmpty($S3aOut)) { $S3aOut = Join-Path $Root "sibe-s3a.exe" }
if ([string]::IsNullOrEmpty($S5Out)) { $S5Out = Join-Path $Root "sibe-s5.exe" }
if ([string]::IsNullOrEmpty($S6Out)) { $S6Out = Join-Path $Root "sibe-s6.exe" }
if ([string]::IsNullOrEmpty($S6bOut)) { $S6bOut = Join-Path $Root "sibe-s6b.exe" }
if ([string]::IsNullOrEmpty($Stage1Out)) { $Stage1Out = Join-Path $Root "sibe-stage1.exe" }

git worktree add --detach $WtInt $IntermediateSha
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
git worktree add --detach $WtS3a $S3aSha
if ($LASTEXITCODE -ne 0) {
    git worktree remove --force $WtInt | Out-Null
    exit $LASTEXITCODE
}
git worktree add --detach $WtS5 $S5Sha
if ($LASTEXITCODE -ne 0) {
    git worktree remove --force $WtS3a | Out-Null
    git worktree remove --force $WtInt | Out-Null
    exit $LASTEXITCODE
}
git worktree add --detach $WtS6 $S6Sha
if ($LASTEXITCODE -ne 0) {
    git worktree remove --force $WtS5 | Out-Null
    git worktree remove --force $WtS3a | Out-Null
    git worktree remove --force $WtInt | Out-Null
    exit $LASTEXITCODE
}
git worktree add --detach $WtS6b $S6bSha
if ($LASTEXITCODE -ne 0) {
    git worktree remove --force $WtS6 | Out-Null
    git worktree remove --force $WtS5 | Out-Null
    git worktree remove --force $WtS3a | Out-Null
    git worktree remove --force $WtInt | Out-Null
    exit $LASTEXITCODE
}

try {
    $env:SIBE_STD = Join-Path $WtInt "std"
    Push-Location (Join-Path $WtInt "compiler")
    try {
        & $BootstrapAbs build . --verify-ir --no-cache -o $IntermediateOut
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    } finally {
        Pop-Location
    }

    $env:SIBE_STD = Join-Path $WtS3a "std"
    Push-Location (Join-Path $WtS3a "compiler")
    try {
        & $IntermediateOut build . --verify-ir --no-cache -o $S3aOut
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    } finally {
        Pop-Location
    }

    $env:SIBE_STD = Join-Path $WtS5 "std"
    Push-Location (Join-Path $WtS5 "compiler")
    try {
        & $S3aOut build . --verify-ir --no-cache -o $S5Out
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    } finally {
        Pop-Location
    }

    $env:SIBE_STD = Join-Path $WtS6 "std"
    Push-Location (Join-Path $WtS6 "compiler")
    try {
        & $S5Out build . --verify-ir --no-cache -o $S6Out
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    } finally {
        Pop-Location
    }

    $env:SIBE_STD = Join-Path $WtS6b "std"
    Push-Location (Join-Path $WtS6b "compiler")
    try {
        & $S6Out build . --verify-ir --no-cache -o $S6bOut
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
            & $S6bOut build . --verify-ir --no-cache -o $Stage1Out
        } else {
            & $S6bOut build . --target $Stage1Target --verify-ir --no-cache -o $Stage1Out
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
    git worktree remove --force $WtS6b | Out-Null
    git worktree remove --force $WtS6 | Out-Null
    git worktree remove --force $WtS5 | Out-Null
    git worktree remove --force $WtS3a | Out-Null
    git worktree remove --force $WtInt | Out-Null
}
