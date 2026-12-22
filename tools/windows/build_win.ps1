# Builds GMWebRTC.dll with CMake (extgen's preset win-x64-release). Usage: build_win.ps1 [-Root <repo folder>] [-Tools <folder with cmake/ninja>]
param([string]$Root = (Resolve-Path "$PSScriptRoot\..\..").Path, [string]$Tools = 'C:\SDKs\tools')
$ErrorActionPreference = 'Continue'
$env:PATH = "$Tools\cmake-4.5.1-windows-x86_64\bin;$Tools\ninja;$env:PATH"
Set-Location "$Root\source\GMWebRTC_gml\extensions\GMWebRTC\source"
cmake --preset win-x64-release 2>&1 | Select-Object -Last 6
cmake --build --preset win-x64-release -- /m:4 2>&1 | Select-String -Pattern 'error|warning C4|-> |Build succeeded|FAILED' | Select-Object -First 80
Get-ChildItem ..\*.dll | Select-Object Name, Length, LastWriteTime | Format-Table -AutoSize | Out-String
