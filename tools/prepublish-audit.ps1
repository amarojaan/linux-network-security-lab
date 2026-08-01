[CmdletBinding()]
param(
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = "Stop"

$textExtensions = @(
    ".conf", ".example", ".md", ".nft", ".py", ".sh", ".txt",
    ".yaml", ".yml", ".json", ".dat", ".ps1", ".cff"
)

$blockedExtensions = @(
    ".cer", ".crt", ".der", ".iso", ".key", ".kdbx", ".ova",
    ".ovf", ".p12", ".pem", ".pfx", ".sav", ".vbox", ".vdi",
    ".vhd", ".vhdx", ".vmdk"
)

$findings = [System.Collections.Generic.List[string]]::new()
$files = Get-ChildItem -LiteralPath $ProjectRoot -Recurse -File -Force |
    Where-Object { $_.FullName -notmatch "[\\/]\.git[\\/]" }

foreach ($file in $files) {
    if ($blockedExtensions -contains $file.Extension.ToLowerInvariant()) {
        $findings.Add("Blocked artifact type: $($file.FullName)")
    }

    if ($file.Length -gt 1MB) {
        $findings.Add("File exceeds 1 MiB review limit: $($file.FullName)")
    }

    if ($textExtensions -notcontains $file.Extension.ToLowerInvariant() -and
        $file.Name -notin @("Dockerfile", "LICENSE", "NOTICE", ".gitignore", ".gitattributes")) {
        continue
    }

    $content = Get-Content -LiteralPath $file.FullName -Raw -ErrorAction Stop
    $relative = [System.IO.Path]::GetRelativePath($ProjectRoot, $file.FullName)

    $secretPatterns = @(
        "-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----",
        "\bghp_[A-Za-z0-9]{30,}\b",
        "\bgithub_pat_[A-Za-z0-9_]{30,}\b",
        "\bAKIA[0-9A-Z]{16}\b",
        '(?im)^\s*(?:password|passwd|secret|token|api[_-]?key)\s*[:=]\s*[''"]?(?!example|changeme|<)[^\s''"]{8,}'
    )

    foreach ($pattern in $secretPatterns) {
        if ($content -match $pattern) {
            $findings.Add("Possible credential in $relative")
            break
        }
    }

    $privateIps = [regex]::Matches(
        $content,
        "(?<![0-9])(?:10\.(?:[0-9]{1,3}\.){2}[0-9]{1,3}|192\.168\.(?:[0-9]{1,3}\.)[0-9]{1,3}|172\.(?:1[6-9]|2[0-9]|3[01])\.(?:[0-9]{1,3}\.)[0-9]{1,3})(?![0-9])"
    ) | ForEach-Object Value | Sort-Object -Unique

    foreach ($ip in $privateIps) {
        if ($ip -notmatch "^10\.77\.0\.(?:[0-9]{1,3})$") {
            $findings.Add("Unexpected private address $ip in $relative")
        }
    }

    if ($content -match "(?i)\b(?:[a-z0-9-]+\.)+(?:internal|intra|lan|local)\b") {
        $findings.Add("Unexpected internal-style domain in $relative")
    }
}

if ($findings.Count -gt 0) {
    $findings | Sort-Object -Unique | ForEach-Object { Write-Error $_ }
    throw "Pre-publication audit failed with $($findings.Count) finding(s)."
}

Write-Host "Pre-publication audit passed for $($files.Count) files."
