<#
.SYNOPSIS
Creates and pushes a validated semantic version tag to trigger `.github/workflows/release-apk.yml`.

.DESCRIPTION
Validates semantic version syntax, checks that the Git working tree is clean on branch `main`,
verifies `pubspec.yaml` version alignment and that the tag does not already exist locally or on `origin`,
then creates an annotated Git tag (`vX.Y.Z` or `vX.Y.Z-prerelease`) and pushes ONLY that tag to `origin`.

.EXAMPLE
.\scripts\release.ps1 -Version 1.0.0

.EXAMPLE
.\scripts\release.ps1 -Version 1.0.0 -DryRun
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$Version,

    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

function Fail([string]$Message) {
    Write-Host "ERROR: $Message" -ForegroundColor Red
    exit 1
}

function Invoke-Git {
    param(
        [Parameter(Mandatory = $true)]
        [string[]]$GitArgs
    )
    $prevErrPref = $ErrorActionPreference
    try {
        $ErrorActionPreference = 'Continue'
        $output = & git @GitArgs 2>&1
        $exitCode = $LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = $prevErrPref
    }
    if ($exitCode -ne 0) {
        $joined = ($output | Out-String).Trim()
        Fail "git $($GitArgs -join ' ') failed: $joined"
    }
    return ($output | Out-String).Trim()
}

# 1. Locate repo root and ensure we run from D:\codeorbit
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
Push-Location $repoRoot
try {
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        Fail "git is not installed or not in PATH."
    }

    # 2. Validate semantic version formatting (accepts '1.0.0' or 'v1.0.0')
    $trimmed = $Version.Trim()
    if ($trimmed -notmatch '^v?([0-9]+\.[0-9]+\.[0-9]+)(-[0-9A-Za-z.-]+)?$') {
        Fail "Invalid semantic version '$Version'. Expected X.Y.Z or X.Y.Z-prerelease (e.g. 1.0.0 or 1.0.0-beta.1)."
    }
    $cleanBase = $Matches[1]
    $preSuffix = if ($Matches[2]) { $Matches[2] } else { '' }
    $cleanFull = "${cleanBase}${preSuffix}"
    $tagName = "v${cleanFull}"

    # 3. Verify pubspec.yaml exists and matches X.Y.Z+BUILD
    $pubspecPath = Join-Path $repoRoot 'pubspec.yaml'
    if (-not (Test-Path $pubspecPath)) {
        Fail "pubspec.yaml not found at '$pubspecPath'."
    }
    $versionLine = Get-Content $pubspecPath | Where-Object { $_ -match '^version:\s*' } | Select-Object -First 1
    if (-not $versionLine) {
        Fail "Could not find a 'version:' line in pubspec.yaml."
    }
    $pubspecRaw = ($versionLine -replace '^version:\s*', '').Trim().Trim('"', "'")
    if ($pubspecRaw -notmatch '^([0-9]+\.[0-9]+\.[0-9]+)\+([1-9][0-9]*)$') {
        Fail "Invalid pubspec.yaml version '$pubspecRaw'. Expected X.Y.Z+BUILD (BUILD >= 1)."
    }
    $pubspecBase = $Matches[1]
    $pubspecCode = $Matches[2]
    if ($pubspecBase -ne $cleanBase) {
        Fail "Version mismatch: requested '$tagName' (base $cleanBase), but pubspec.yaml has '$pubspecRaw'. Update pubspec.yaml on main first."
    }

    # 4. Ensure current branch is main
    $currentBranch = Invoke-Git -GitArgs @('rev-parse', '--abbrev-ref', 'HEAD')
    if ($currentBranch -ne 'main') {
        Fail "Releases must be tagged from branch 'main'. Current branch is '$currentBranch'."
    }

    # 5. Ensure Git working tree is clean (including untracked files)
    $status = & git status --porcelain
    if ($LASTEXITCODE -ne 0) {
        Fail "git status failed."
    }
    if ($status) {
        Fail "Git working tree is not clean. Commit or stash all changes on 'main' before creating a release tag."
    }

    # 6. Check origin remote exists and tag is unused both locally and remotely
    $originUrl = Invoke-Git -GitArgs @('remote', 'get-url', 'origin')
    $localTag = (& git tag -l $tagName | Out-String).Trim()
    if ($localTag -eq $tagName) {
        Fail "Tag '$tagName' already exists locally. Never reuse release tags; bump version and build number instead."
    }
    $remoteTag = (& git ls-remote --tags origin "refs/tags/$tagName" | Out-String).Trim()
    if ($LASTEXITCODE -ne 0) {
        Fail "Failed to query remote tags from origin ($originUrl)."
    }
    if ($remoteTag) {
        Fail "Tag '$tagName' already exists on origin ($originUrl). Bump version and build number instead."
    }

    # 7. Ensure main HEAD is aligned with origin/main if remote ref exists
    $prevErrPref = $ErrorActionPreference
    try {
        $ErrorActionPreference = 'Continue'
        & git fetch origin main --quiet 2>&1 | Out-Null
        $fetchExit = $LASTEXITCODE
        $remoteMain = (& git rev-parse --verify origin/main 2>&1 | Out-String).Trim()
        $revExit = $LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = $prevErrPref
    }
    if ($fetchExit -eq 0 -and $revExit -eq 0 -and $remoteMain) {
        $localHead = Invoke-Git -GitArgs @('rev-parse', 'HEAD')
        if ($localHead -ne $remoteMain) {
            $aheadBehind = Invoke-Git -GitArgs @('rev-list', '--left-right', '--count', 'origin/main...HEAD')
            Fail "Local 'main' ($localHead) is not aligned with 'origin/main' ($remoteMain) [behind ahead: $aheadBehind]. Pull or push 'main' cleanly first."
        }
    }

    Write-Host "Validated release metadata:" -ForegroundColor Cyan
    Write-Host "  Tag:          $tagName"
    Write-Host "  pubspec.yaml: $pubspecBase+$pubspecCode"
    Write-Host "  Branch:       $currentBranch ($originUrl)"

    if ($DryRun) {
        Write-Host ""
        Write-Host "[DryRun] Validation passed. No tag created or pushed." -ForegroundColor Yellow
        exit 0
    }

    # 8. Create annotated tag and push ONLY that tag to origin
    $null = Invoke-Git -GitArgs @('tag', '-a', $tagName, '-m', "CodeOrbit $tagName (build $pubspecCode)")
    $null = Invoke-Git -GitArgs @('push', 'origin', "refs/tags/$tagName")

    Write-Host ""
    Write-Host "SUCCESS: Created and pushed tag '$tagName' to origin." -ForegroundColor Green
    Write-Host "GitHub Actions workflow: https://github.com/kamaleshio/code-orbit/actions/workflows/release-apk.yml"
    Write-Host "Public Releases page:    https://github.com/kamaleshio/code-orbit/releases"
}
finally {
    Pop-Location
}
