# Runs the latest tagged release of AIOT IMORA

$latestTag = (Invoke-RestMethod https://api.github.com/repos/indrautomoputra/aiot_imora/tags).Name | Select-Object -First 1
$uri = "https://github.com/indrautomoputra/aiot_imora/releases/download/$latestTag/aiot-imora.ps1"
$scriptPath = Join-Path $env:TEMP "aiot-imora-$latestTag.ps1"

Invoke-WebRequest -Uri $uri -OutFile $scriptPath -UseBasicParsing -ErrorAction Stop

$executable = if ($PSVersionTable.PSEdition -eq 'Core') { 'pwsh.exe' } else { 'powershell.exe' }
$currentPowerShell = Join-Path $PSHOME $executable
& $currentPowerShell -ExecutionPolicy Bypass -NoProfile -File $scriptPath
