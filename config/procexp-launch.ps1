$ErrorActionPreference = 'Continue'
# Pre-accept the Sysinternals EULA for this user so first launch is clean
$key = 'HKCU:\Software\Sysinternals\Process Explorer'
New-Item -Path $key -Force | Out-Null
New-ItemProperty -Path $key -Name 'EulaAccepted' -Value 1 -PropertyType DWord -Force | Out-Null
$p = Start-Process 'C:\Users\hyper\bobbi-system\tools\procexp64.exe' -PassThru
Start-Sleep -Seconds 8
$alive = Get-Process -Id $p.Id -ErrorAction SilentlyContinue
$any = Get-Process procexp64 -ErrorAction SilentlyContinue
$out = "launched pid $($p.Id); started-process-alive=$([bool]$alive); procexp64 processes running: $(@($any).Count)"
$out | Out-File 'C:\Users\hyper\bobbi-system\tools\procexp-launch-check.txt' -Encoding utf8
Write-Output $out
