# Developer machine bootstrap for Windows PowerShell & PowerShell 7
# Ensures fnm + Node LTS are present, then hands off to @vpnsin-labs/devsetup.

$ErrorActionPreference = 'Stop'

function Write-Info  { Write-Host "  -> $args" -ForegroundColor Cyan }
function Write-Ok    { Write-Host "  v  $args" -ForegroundColor Green }
function Write-Warn  { Write-Host "  !  $args" -ForegroundColor Yellow }
function Write-Err   { Write-Host "  x  $args" -ForegroundColor Red }

# Detect shell type for fnm
$shellType = if ($PSVersionTable.PSEdition -eq "Core") { "powershell" } else { "power-shell" }

# ── Check for Node ────────────────────────────────────────────────────────────
if (Get-Command node -ErrorAction SilentlyContinue) {
    Write-Ok "Node.js $(node --version) already available"
}
else {
    # Install fnm if missing
    if (-not (Get-Command fnm -ErrorAction SilentlyContinue)) {
        Write-Info "Installing fnm (Fast Node Manager)..."

        if (Get-Command winget -ErrorAction SilentlyContinue) {
            winget install --silent --id Schniz.fnm
        }
        else {
            Write-Err "winget not found. Install Node.js manually from https://nodejs.org then re-run."
            exit 1
        }

        # Reload PATH so fnm is available immediately
        $machinePath = [System.Environment]::GetEnvironmentVariable('PATH', 'Machine')
        $userPath    = [System.Environment]::GetEnvironmentVariable('PATH', 'User')
        $env:PATH    = "$machinePath;$userPath"
    }

    Write-Info "Installing Node.js LTS via fnm..."
    fnm install lts-latest
    fnm default lts-latest

    # Apply fnm env for this session (fixes System.Object[] issue)
    Write-Info "Applying fnm environment..."
    $fnmEnv = fnm env --shell $shellType | Out-String
    Invoke-Expression $fnmEnv

    Write-Ok "Node.js $(node --version) installed"
}

# ── Run devsetup ──────────────────────────────────────────────────────────────
Write-Host ""
Write-Host "devsetup - developer machine bootstrap" -ForegroundColor White
Write-Host ""
npx @vpnsin-labs/devsetup @args
