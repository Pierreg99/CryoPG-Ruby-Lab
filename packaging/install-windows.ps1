param([string]$Prefix = (Join-Path $env:LOCALAPPDATA 'CryoPG\RubySuiteV3'))
$ErrorActionPreference = 'Stop'
& ruby (Join-Path $PSScriptRoot 'install.rb') $Prefix
exit $LASTEXITCODE
