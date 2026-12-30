# Regenerate compiler/src/support/embedded_std.sib from std/*/*.sib.
$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $PSScriptRoot
$stdRoot = Join-Path $repoRoot "std"
$outFile = Join-Path $repoRoot "compiler\src\support\embedded_std.sib"

$modules = @()
Get-ChildItem -Path $stdRoot -Directory | Sort-Object Name | ForEach-Object {
    $modName = $_.Name
    $srcPath = Join-Path $_.FullName "$modName.sib"
    if (Test-Path -LiteralPath $srcPath -PathType Leaf) {
        $modules += [PSCustomObject]@{
            Name = "std/$modName"
            Path = $srcPath
        }
    }
}

if ($modules.Count -eq 0) {
    throw "No std modules found under $stdRoot"
}

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$sb = New-Object System.Text.StringBuilder
[void]$sb.Append("// Auto-generated embedded standard library modules (run tools/sync_embedded_std.ps1 or .sh)`n")
[void]$sb.Append("pub {`n")
[void]$sb.Append("    func moduleNamesCsv() string {`n")
$namesCsv = ($modules | ForEach-Object { $_.Name }) -join ","
[void]$sb.Append("        `"$namesCsv`"`n")
[void]$sb.Append("    }`n`n")
[void]$sb.Append("    func lookup(path: string) ?string {`n")

foreach ($m in $modules) {
    $raw = [System.IO.File]::ReadAllText($m.Path, $utf8NoBom)
    $raw = $raw.Replace("`r`n", "`n").Replace("`r", "`n")
    $esc = $raw.Replace("\", "\\").Replace("`"", "\""").Replace("`n", "\n").Replace("`t", "\t").Replace([string][char]0, "\0")
    [void]$sb.Append("        if path == `"$($m.Name)`" { return `"$esc`" }`n")
}

[void]$sb.Append("        null`n")
[void]$sb.Append("    }`n")
[void]$sb.Append("}`n")

[System.IO.File]::WriteAllText($outFile, $sb.ToString(), $utf8NoBom)
Write-Host "Generated $outFile with $($modules.Count) module(s)."
