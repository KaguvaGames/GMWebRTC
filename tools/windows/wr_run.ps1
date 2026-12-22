# Builds the GMWebRTC demo with Igor and runs its self-test (GMWEBRTC_AUTOTEST=1), or with -Pair the pair test against
# another copy through the example signalling server (-Signal <url> -Room <name>). Must run in the desktop session
# (see wr_task.ps1). -NoBuild runs the game built last time.
# Usage: wr_run.ps1 -Root <repo folder> -Work <scratch folder> [-Pair -Signal <url> -Room <name> [-Tag x | -Copies 2]] [-NoBuild]
param([string]$Root = (Resolve-Path "$PSScriptRoot\..\..").Path, [string]$Work = "$env:TEMP\GMWebRTC\work",
    [switch]$Pair, [string]$Signal = '', [string]$Room = 'pair', [switch]$NoBuild, [int]$Seconds = 300,
    [string]$Tag = '', [int]$Copies = 1)
# -Tag <x>: the pair log is gmwebrtc_pair_log<x>.txt. -Copies 2: two copies of the game play the pair test against each
# other on this machine (tags a and b)
$ErrorActionPreference = 'Continue'
$proj = "$Root\source\GMWebRTC_gml\GMWebRTC.yyp"
$out = "$Work\out"
New-Item -ItemType Directory -Force $Work, $out | Out-Null
Get-ChildItem $out -File | Remove-Item -Force
$rtRoot = 'C:\ProgramData\GameMakerStudio2\Cache\runtimes'
$rt = (Get-ChildItem $rtRoot -Directory -Filter 'runtime-*' | Sort-Object { [version]($_.Name -replace 'runtime-', '') } -Descending | Select-Object -First 1).FullName
$igor = Join-Path $rt 'bin\igor\windows\x64\Igor.exe'
$runner = Join-Path $rt 'windows\x64\Runner.exe'
$uf = Get-ChildItem "$env:APPDATA\GameMakerStudio2" -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'licence.plist') } | Select-Object -First 1
"runtime: $rt"
$bin = "$Work\bin"
if (-not $NoBuild) {
# a stale Igor cache runs old GML: always start clean
Remove-Item -Recurse -Force "$Work\cache", "$Work\temp", "$Work\game.zip" -ErrorAction SilentlyContinue
$bin = "$Work\bin"
Remove-Item -Recurse -Force $bin -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force $bin | Out-Null
# Igor builds a copy of the project, never the repo folder
$copy = "$Work\proj"
Remove-Item -Recurse -Force $copy -ErrorAction SilentlyContinue
robocopy (Split-Path $proj) $copy /E /XD source out .git /NFL /NDL /NJH /NJS /NP | Out-Null
$proj = Join-Path $copy (Split-Path $proj -Leaf)
Push-Location $Work
& $igor -j=8 "--project=$proj" "--rp=$rt" "--uf=$($uf.FullName)" "--cache=$Work\cache" "--temp=$Work\temp" "--of=$bin\game.win" "--tf=$Work\game.zip" -r=VM -- windows PackageZip *> "$out\igor.log"
Pop-Location
if (-not (Test-Path "$Work\game.zip")) {
    'COMPILE FAILED'
    Select-String -Path "$out\igor.log" -Pattern 'error|Error' | ForEach-Object { $_.Line } | Select-Object -Unique -First 40
    Get-Content "$out\igor.log" -Tail 25
    exit 1
}
'build ok'
if (Select-String -Path "$out\igor.log" -Pattern '^Error :|Final Compile\.\.\.Error' -Quiet) { 'GML ERRORS'; Select-String -Path "$out\igor.log" -Pattern 'Error :' | ForEach-Object { $_.Line }; exit 1 }
Expand-Archive "$Work\game.zip" -DestinationPath $bin -Force
}
Get-ChildItem $bin -Filter *.dll | ForEach-Object { "  bin: $($_.Name) $($_.Length)" }
$save = Join-Path $env:LOCALAPPDATA 'GMWebRTC'
if ($Pair) {
    $env:GMWEBRTC_PAIR = '1'; $env:GMWEBRTC_SIGNAL = $Signal; $env:GMWEBRTC_ROOM = $Room
    $tags = if ($Copies -gt 1) { @('a', 'b', 'c', 'd')[0..($Copies - 1)] } else { @($Tag) }
} else { $env:GMWEBRTC_AUTOTEST = '1'; $tags = @('') }
foreach ($t in $tags) {
    $f = if ($Pair) { "gmwebrtc_pair_log$t.txt" } else { 'gmwebrtc_autotest_*' }
    Get-ChildItem $save -Filter $f -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -Confirm:$false
}
$procs = @()
foreach ($t in $tags) {
    $env:GMWEBRTC_TAG = $t
    $procs += Start-Process -FilePath $runner -ArgumentList "-game `"$bin\data.win`" -debugoutput `"$out\runner$t.log`"" -WorkingDirectory $bin -PassThru
    Start-Sleep -Seconds 2
}
$t0 = Get-Date
foreach ($p in $procs) {
    $left = [Math]::Max(1, $Seconds - ((Get-Date) - $t0).TotalSeconds)
    if (-not $p.WaitForExit([int]($left * 1000))) { $p.Kill(); 'TIMEOUT' }
    "exit code: $($p.ExitCode)"
}
Get-ChildItem $save -Filter 'gmwebrtc_*' -File -ErrorAction SilentlyContinue | Copy-Item -Destination $out
foreach ($t in $tags) {
    $log = if ($Pair) { "gmwebrtc_pair_log$t.txt" } else { 'gmwebrtc_autotest_log.txt' }
    if ($tags.Count -gt 1) { "== copy $t" }
    if (Test-Path "$out\$log") { Get-Content "$out\$log" } else { "NO $log" }
    Select-String -Path "$out\runner$t.log" -Pattern 'ERROR|exception|Exception|not found|failed to load' -ErrorAction SilentlyContinue |
        ForEach-Object { $_.Line } | Select-Object -First 30
}
