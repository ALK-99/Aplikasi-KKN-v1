# Rilis otomatis: commit (opsional) -> push main -> tag v* -> push tag -> Actions build+deploy
# Dipanggil dari root repo. Contoh:
#   .\scripts\release.ps1 -Version 1.23.0 -Message "Perbaikan keamanan"
#   .\scripts\release.ps1 -Version 1.23.0   # tanpa commit baru, hanya tag
param(
    [Parameter(Mandatory = $true)]
    [string] $Version,
    [string] $Message = "Rilis v$Version",
    [switch] $NoCommit
)

$ErrorActionPreference = "Stop"
$tag = "v$Version"
if ($tag -notmatch '^v\d+\.\d+\.\d+$') {
    throw "Versi harus seperti 1.23.0 (tanpa huruf v di parameter -Version)"
}

$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location $root

if (-not $NoCommit) {
    $status = git status --porcelain
    if ($status) {
        git add -A
        git reset HEAD app/keystore-b64.txt 2>$null
        git reset HEAD app/keystore.properties 2>$null
        git reset HEAD app/*.jks 2>$null
        git reset HEAD app/google-services.json 2>$null
        git commit -m $Message
    }
}

git push origin main
if (git rev-parse "$tag" 2>$null) {
    throw "Tag $tag sudah ada. Naikkan nomor versi."
}
git tag $tag
git push origin $tag
Write-Host "OK: push main + tag $tag. Cek tab Actions untuk build APK dan deploy rules."
