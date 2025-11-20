# start-dev.ps1
# Safe developer start script for Windows PowerShell
# - kills any process using ports 3000 or 5000
# - optionally installs dependencies
# - starts backend and frontend in new PowerShell windows

param(
  [switch]$ForceInstall
)

$root = Split-Path -Parent $MyInvocation.MyCommand.Definition
Write-Host "Project root: $root"

function Kill-PortProcesses([int]$port) {
  try {
    $conns = Get-NetTCPConnection -LocalPort $port -ErrorAction SilentlyContinue
    if ($conns) {
      $processIds = $conns | Select-Object -ExpandProperty OwningProcess -Unique
      foreach ($processId in $processIds) {
        try {
          Write-Host "Stopping process $processId using port $port..."
          Stop-Process -Id $processId -Force -ErrorAction Stop
        } catch {
          Write-Warning "Failed to stop process $($processId): $($_)"
        }
      }
    } else {
      Write-Host "No process found on port $port"
    }
  } catch {
    Write-Warning "Could not query port $($port): $($_)"
  }
}

Write-Host "Stopping processes on ports 3000 and 5000 (if any)..."
Kill-PortProcesses 3000
Kill-PortProcesses 5000

if ($ForceInstall) {
  Write-Host "Installing dependencies for backend and frontend (this may take a while)..."
  Push-Location "$root\backend"
  npm install
  Pop-Location

  Push-Location "$root\frontend"
  npm install
  Pop-Location
}

# Helper to start a PowerShell window for a given folder and command
function Start-Window([string]$workingDir, [string]$command, [string]$title) {
  $psCommand = "cd `"$workingDir`"; $command"
  Start-Process -FilePath powershell -ArgumentList ('-NoExit','-Command', $psCommand) -WindowStyle Normal -WorkingDirectory $workingDir
  Write-Host "Started: $title"
}

# Start backend
$backendDir = "$root\backend"
if (Test-Path $backendDir) {
  Write-Host "Starting backend in new window..."
  Start-Window $backendDir 'npm start' 'Backend'
} else {
  Write-Warning "Backend folder not found at $backendDir"
}

Start-Sleep -Seconds 2

# Start frontend
$frontendDir = "$root\frontend"
if (Test-Path $frontendDir) {
  Write-Host "Starting frontend in new window..."
  Start-Window $frontendDir 'npm start' 'Frontend'
} else {
  Write-Warning "Frontend folder not found at $frontendDir"
}

Write-Host "Done. Backend and frontend should be running in separate PowerShell windows."