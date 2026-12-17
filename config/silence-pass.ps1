$ErrorActionPreference = 'Continue'
$log = @()

# --- 1. Delete spent one-shot Bobbi tasks (scripts remain on disk) ---
$spent = @('BobbiCouncilSmoke','BobbiCouncilSmoke2','BobbiCUFinisher','BobbiCUFinisher2','BobbiCUFinisher3',
  'BobbiCUSmoke','BobbiCUWin32','BobbiDesktopProbe','BobbiDiagShot','BobbiF4bFix','BobbiMimoProof','BobbiMuseProbe',
  'BobbiPiBaseline','BobbiPiBomProbe','BobbiPiLeg','BobbiPiReviewerProbes','BobbiPiSgpProbe5','BobbiProcExp',
  'BobbiSgpProbe','BobbiSgpQuotaProbe','BobbiTuningV3','BobbiUserscriptInstall')
foreach ($t in $spent) {
    if (Get-ScheduledTask -TaskName $t -ErrorAction SilentlyContinue) {
        Unregister-ScheduledTask -TaskName $t -Confirm:$false
        $log += "deleted task $t"
    }
}

# --- 2. Hide the kept powershell-action tasks ---
$keep = @('BobbiCaptureRollout','BobbiRelaunch5','BobbiRelaunchDead','BobbiFleetLaunch','BobbiFleetWave1','BobbiFleetWave2')
foreach ($t in $keep) {
    $task = Get-ScheduledTask -TaskName $t -ErrorAction SilentlyContinue
    if ($task) {
        $act = $task.Actions[0]
        if ($act.Arguments -notmatch 'WindowStyle') {
            $newArgs = '-WindowStyle Hidden ' + $act.Arguments
            $newAct = New-ScheduledTaskAction -Execute $act.Execute -Argument $newArgs
            Set-ScheduledTask -TaskName $t -Action $newAct | Out-Null
            $log += "hidden action: $t"
        }
    }
}

# --- 3. Cold archive (disabled, future job): convert python action to wscript-silent ---
$vbsCold = 'C:\Users\hyper\bobbi-system\cold-archive-silent.vbs'
Set-Content -Path $vbsCold -Value 'Set sh = CreateObject("WScript.Shell")' + "`r`n" + 'sh.Run "C:\Python315\python.exe C:\Users\hyper\bobbi-system\archive-build.py", 0, False' -Encoding ASCII
$task = Get-ScheduledTask -TaskName 'BobbiColdArchive' -ErrorAction SilentlyContinue
if ($task) {
    $newAct = New-ScheduledTaskAction -Execute 'wscript.exe' -Argument $vbsCold
    Set-ScheduledTask -TaskName 'BobbiColdArchive' -Action $newAct | Out-Null
    $log += 'BobbiColdArchive converted to wscript-silent'
}

# --- 4. HyperNexus-Soak: same conversion, vbs in the repo scripts dir (repo convention) ---
$vbsSoak = 'C:\Users\hyper\workspace\HyperNexus\scripts\soak-silent.vbs'
Set-Content -Path $vbsSoak -Value 'Set sh = CreateObject("WScript.Shell")' + "`r`n" + 'sh.Run "cmd /c node C:\Users\hyper\workspace\HyperNexus\scripts\soak-trpc.cjs --minutes 15 --interval 6 > ""C:\Users\hyper\workspace\HyperNexus\.hypernexus\logs\soak-trpc.log"" 2>&1", 0, False' -Encoding ASCII
$task = Get-ScheduledTask -TaskName 'HyperNexus-Soak' -ErrorAction SilentlyContinue
if ($task) {
    $newAct = New-ScheduledTaskAction -Execute 'wscript.exe' -Argument $vbsSoak
    Set-ScheduledTask -TaskName 'HyperNexus-Soak' -Action $newAct | Out-Null
    $log += 'HyperNexus-Soak converted to wscript-silent'
}

# --- 5. Bridge self-hide patch ---
$bridge = 'C:\Users\hyper\bobbi-system\computer-use\bridge.py'
Copy-Item $bridge ($bridge + '.bak-2026-12-12-popup') -Force
$src = Get-Content $bridge -Raw
$anchor = "sys.stderr.write('computer-use bridge starting\n')"
$patch = $anchor + "`r`n`r`n# Hide our own console window: MCP hosts spawn us per session and a visible`r`n# console per spawn flashes on the desktop (Robert field report, Dec 12, 2026).`r`ntry:`r`n    _hwnd = ctypes.windll.kernel32.GetConsoleWindow()`r`n    if _hwnd:`r`n        ctypes.windll.user32.ShowWindow(_hwnd, 0)  # SW_HIDE`r`nexcept Exception:`r`n    pass"
if ($src -match 'SW_HIDE') { $log += 'bridge already patched' }
elseif ($src.Contains($anchor)) {
    $src = $src.Replace($anchor, $patch)
    Set-Content -Path $bridge -Value $src -Encoding UTF8 -NoNewline
    $log += 'bridge.py self-hide patched'
} else { $log += 'bridge anchor NOT FOUND - patch skipped' }

$log | ForEach-Object { Write-Output $_ }
Write-Output 'SILENCE-PASS DONE'
