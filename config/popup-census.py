import subprocess

def ps(cmd):
    r = subprocess.run(['powershell', '-NoProfile', '-Command', cmd],
                       capture_output=True, text=True, timeout=120, errors='replace')
    return (r.stdout or '') + (r.stderr or '')

out = []
out.append('=== SCHEDULED TASKS (Bobbi* + HyperNexus*) actions ===')
out.append(ps("Get-ScheduledTask | Where-Object { $_.TaskName -like 'Bobbi*' -or $_.TaskName -like 'HyperNexus*' } | ForEach-Object { $t = $_; $a = ($t.Actions | ForEach-Object { $_.Execute + ' ' + $_.Arguments }) -join ' | '; Write-Output ($t.TaskName + ' [' + $t.State + '] :: ' + $a) }"))
out.append('=== PYTHON PROCESSES (potential visible servers) ===')
out.append(ps("Get-CimInstance Win32_Process -Filter \"Name='python.exe'\" | ForEach-Object { Write-Output ($_.ProcessId.ToString() + ' parent=' + $_.ParentProcessId + ' :: ' + $_.CommandLine.Substring(0, [Math]::Min(130, $_.CommandLine.Length))) }"))
out.append('=== CONHOST / CONSOLE HOSTS count ===')
out.append(ps("(Get-Process conhost -ErrorAction SilentlyContinue).Count; (Get-Process powershell -ErrorAction SilentlyContinue).Count"))
out.append('=== POWERSHELL NOT PARENTED BY WindowsTerminal (visible candidates) ===')
out.append(ps("$wt = Get-Process WindowsTerminal -ErrorAction SilentlyContinue; Get-CimInstance Win32_Process -Filter \"Name='powershell.exe'\" | Where-Object { $_.ParentProcessId -ne ($wt.Id) } | ForEach-Object { $cl = $_.CommandLine; if ($cl) { Write-Output ($_.ProcessId.ToString() + ' parent=' + $_.ParentProcessId + ' :: ' + $cl.Substring(0, [Math]::Min(110, $cl.Length))) } } | Select-Object -First 30"))
open(r'C:\Users\hyper\bobbi-system\popup-census-out.txt', 'w', encoding='utf-8').write('\n'.join(out))
print('census written')
