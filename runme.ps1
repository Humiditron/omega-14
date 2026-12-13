$ErrorActionPreference = "Stop"

$TaskName = "OmegaFourteen"
$DefaultRepoDir = "C:\Users\someGuy\Documents\GitHub\omega-14"
$RepoDir = if ($PSScriptRoot -and (Test-Path (Join-Path $PSScriptRoot "serve.py"))) {
  $PSScriptRoot
} else {
  $DefaultRepoDir
}

$ServeScript = Join-Path $RepoDir "serve.py"
if (-not (Test-Path $ServeScript)) {
  throw "Could not find serve.py at: $ServeScript"
}

$PythonCandidates = @(
  "C:\Python314\pythonw.exe",
  (Get-Command pythonw.exe -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source -ErrorAction SilentlyContinue),
  (Get-Command python.exe -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source -ErrorAction SilentlyContinue)
) | Where-Object { $_ -and (Test-Path $_) }

$PythonExe = $PythonCandidates | Select-Object -First 1
if (-not $PythonExe) {
  throw "Could not locate pythonw.exe or python.exe."
}

# Stop existing task instance if already running so changes take effect cleanly
Stop-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue

$Action = New-ScheduledTaskAction `
  -Execute $PythonExe `
  -Argument "`"$ServeScript`" --no-browser" `
  -WorkingDirectory $RepoDir

$Trigger = New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME
$Settings = New-ScheduledTaskSettingsSet `
  -AllowStartIfOnBatteries `
  -DontStopIfGoingOnBatteries `
  -ExecutionTimeLimit ([TimeSpan]::Zero) `
  -MultipleInstances IgnoreNew

Register-ScheduledTask `
  -TaskName $TaskName `
  -Action $Action `
  -Trigger $Trigger `
  -Settings $Settings `
  -Force | Out-Null

Start-ScheduledTask -TaskName $TaskName

$PortFile = Join-Path $RepoDir ".serve_port"
for ($i = 0; $i -lt 15; $i++) {
  if (Test-Path $PortFile) {
    $Url = (Get-Content $PortFile -Raw).Trim()
    if ($Url) {
      Write-Host "OMEGA // 14 server running at $Url"
      break
    }
  }
  Start-Sleep -Milliseconds 200
}
