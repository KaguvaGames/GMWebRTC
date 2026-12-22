param([string]$Out = "D:\gmwebrtc_build\android", [switch]$Autotest, [string]$Settings = "", [string]$Android = "D:\Android",
    [string]$Runtime = "C:\ProgramData\GameMakerStudio2\Cache\runtimes\runtime-2024.14.4.268")
# Builds the GMWebRTC demo APK from a COPY of the project (never the repo folder).
#   powershell -ExecutionPolicy Bypass -File tools\windows\wr_apk.ps1
# -Autotest: it tests itself and writes to logcat. -Settings "pair=1&signal=http://<server>:8787&room=<r>&tag=<t>": the pair
# test instead (phones have no command line).
# Output: <Out>\gmwebrtc-demo-debugkey-<yyyyMMdd-HHmm>-<commit>.apk, a release build signed with Android's
# debug key (install it with: adb install -r <apk>).
# Toolchain (same as PO_1's tools/build_android.ps1): the folder -Android with jdk17, sdk and gm_user, a
# copy of GameMaker's user folder (licence + local_settings.json with the jdk / sdk / ndk paths), so the IDE's own
# settings stay untouched. Runtime 2024.14.4.268.
# Igor's release build stops at Gradle without a keystore ("path may not be null"): the script then removes the empty
# release signing from the generated Gradle project, signs with the debug key and runs assembleRelease itself.
$ErrorActionPreference = "Continue"  # PowerShell 5 turns a native tool's stderr into errors: failures are checked below
$repo = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$project = "$repo\source\GMWebRTC_gml"
$rt = $Runtime
$igor = "$rt\bin\igor\windows\x64\Igor.exe"
$env:JAVA_HOME = "$Android\jdk17"; $env:ANDROID_HOME = "$Android\sdk"; $env:ANDROID_SDK_ROOT = "$Android\sdk"
$env:GRADLE_OPTS = "-Dorg.gradle.daemon=false"   # a leftover daemon kept Igor's log open (PO_1, 2026-11-26)

$stamp = Get-Date -Format "yyyyMMdd-HHmm"
$commit = (git -C $repo rev-parse --short HEAD 2>$null)
if (-not $commit) { $commit = "nocommit" } else { $commit = $commit.Trim() }
if (git -C $repo status --porcelain 2>$null) { $commit += "-dirty" }
$src = "$Out\src_$stamp"
New-Item -ItemType Directory -Force $src | Out-Null
robocopy $project $src /E /XD "$project\extensions\GMWebRTC\source" /XF *.dylib *.dll GMWebRTC.zip /R:5 /W:2 /NFL /NDL /NJH /NJS /NP | Out-Null
# the native libraries first: tools\windows\wr_android.ps1 (on a machine with an NDK)
foreach ($l in 'arm64-v8a', 'x86_64') {
    if (-not (Test-Path "$src\extensions\GMWebRTC\AndroidSource\libs\$l\libGMWebRTC.so")) { throw "Missing libGMWebRTC.so for $l" }
}
# phones (arm64) and emulators (x86_64)
$opt = "$src\options\android\options_android.yy"
[IO.File]::WriteAllText($opt, [IO.File]::ReadAllText($opt).Replace('"option_android_arch_x86_64":false', '"option_android_arch_x86_64":true'))
$kind = 'demo'
if ($Autotest) {
    $kind = 'autotest'
    $s = "$src\scripts\scr_wr_demo\scr_wr_demo.gml"
    [IO.File]::WriteAllText($s, [IO.File]::ReadAllText($s).Replace('DEMO_AUTOTEST false', 'DEMO_AUTOTEST true'))
}
if ($Settings) {
    $kind = 'pair'
    $s = "$src\scripts\scr_wr_demo\scr_wr_demo.gml"
    [IO.File]::WriteAllText($s, [IO.File]::ReadAllText($s).Replace('DEMO_SETTINGS ""', "DEMO_SETTINGS `"$Settings`""))
    # Android refuses plain http:// by default ("Cleartext HTTP traffic not permitted"): the example server on a home
    # network has no https, so this test build allows it (Game Options > Android > Inject to application tag)
    if ($Settings -match 'signal=http:') {
        [IO.File]::WriteAllText($opt, [IO.File]::ReadAllText($opt).Replace('"option_android_application_tag_inject":""', '"option_android_application_tag_inject":"android:usesCleartextTraffic=\"true\""'))
    }
}
$pkg = "com.kaguva.gmwebrtc"

# Runs a command file that writes to $log. Igor sometimes freezes: when the log stands still for 8 minutes and the programs it
# started use no processor time either, they are stopped (by process id). Returns whether it ended by itself.
function Invoke-Watched([string]$File) {
    $p = Start-Process -FilePath "cmd.exe" -ArgumentList "/c `"`"$File`"`"" -WindowStyle Hidden -PassThru
    $size = -1; $since = Get-Date; $cpu = -1
    while (-not $p.HasExited) {
        Start-Sleep 5
        $now = if (Test-Path $log) { (Get-Item $log).Length } else { 0 }
        if ($now -ne $size) { $size = $now; $since = Get-Date; $cpu = -1; continue }
        if (((Get-Date) - $since).TotalMinutes -lt 8) { continue }
        $all = @(Get-CimInstance Win32_Process); $ids = @($p.Id); $used = 0
        for ($i = 0; $i -lt $ids.Count -and $i -lt 500; $i++) {
            foreach ($c in $all) {
                if ($c.ProcessId -eq $ids[$i]) { $used += ($c.KernelModeTime + $c.UserModeTime) / 1e7 }
                if ($c.ParentProcessId -eq $ids[$i] -and $ids -notcontains $c.ProcessId) { $ids += $c.ProcessId }
            }
        }
        if ($cpu -ge 0 -and $used - $cpu -lt 1) {
            Write-Host "frozen, stopped: $File"
            & taskkill.exe /T /F /PID $p.Id | Out-Null
            return $false
        }
        $cpu = $used; Start-Sleep 55   # looks a second time before it stops anything
    }
    return $true
}

$log = "$Out\igor_$stamp.log"
Start-Process -WindowStyle Hidden "$env:ANDROID_HOME\platform-tools\adb.exe" "start-server"; Start-Sleep 3
Push-Location $src   # Igor writes output\<Project> under the folder it starts from: keep it in the copy
# cmd writes the log: PowerShell's own *> would wait for Gradle's background process, which never closes the pipe
$bat = "$src\igor.bat"
[IO.File]::WriteAllText($bat, "@`"$igor`" -j=4 `"--project=$src\GMWebRTC.yyp`" `"--user=$Android\gm_user`" `"--runtimePath=$rt`" `"--cache=$src\_cache`" `"--temp=$src\_temp`" `"--config=Default`" `"--tf=$src\GMWebRTC.apk`" -- Android Package > `"$log`" 2>&1`r`n", [Text.Encoding]::Default)
if (-not (Invoke-Watched $bat)) {
    Remove-Item -Recurse -Force "$src\_cache", "$src\_temp" -ErrorAction SilentlyContinue
    if (-not (Invoke-Watched $bat)) { throw "Igor froze twice: see $log" }
}
Pop-Location
$proj = "$src\_cache\android\Default"
$gradle = "$proj\$pkg\build.gradle"
if (-not (Test-Path $gradle)) { throw "Igor made no Gradle project: see $log" }
$g = [IO.File]::ReadAllText($gradle)
$g = [regex]::Replace($g, "(?s)\tsigningConfigs \{.*?\n    \}\r?\n", "", 1)
$g = $g.Replace("signingConfig signingConfigs.release", "")
$g = $g.Replace("getIsDefault().set(true)", "getIsDefault().set(true)`n`t`t`tsigningConfig signingConfigs.debug")
[IO.File]::WriteAllText($gradle, $g)
Remove-Item "$proj\$pkg\build\outputs\apk\release\*.apk" -ErrorAction SilentlyContinue
$bat2 = "$src\gradle.bat"
[IO.File]::WriteAllText($bat2, "@call `"$proj\gradle\gradlew.bat`" --no-daemon -p `"$proj`" assembleRelease >> `"$log`" 2>&1`r`n", [Text.Encoding]::Default)
if (-not (Invoke-Watched $bat2)) { throw "Gradle froze: see $log" }
$apk = Get-ChildItem "$proj\$pkg\build\outputs\apk\release\*.apk" -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName
if (-not $apk) { throw "No APK: see $log" }
$final = "$Out\gmwebrtc-$kind-debugkey-$stamp-$commit.apk"
Copy-Item $apk $final
"APK: $final ($([math]::Round((Get-Item $final).Length/1MB, 1)) MB)"
"Log: $log"
