# Usage: powershell -NoProfile -File tests\run_tests.ps1 [-Daomai PATH] [-Ffmpeg PATH]
param([string]$Daomai = 'daomai', [string]$Ffmpeg = 'ffmpeg')
Set-Location (Split-Path -Parent $PSScriptRoot)
New-Item -ItemType Directory -Force work | Out-Null
foreach ($name in 'test_aac', 'aac_cli', 'snr') {
    & $Daomai build "tests/$name.tg" --path . --release -o "work/$name.exe"
    if ($LASTEXITCODE -ne 0) { Write-Host "FAILED $name (build)"; exit 1 }
}
Remove-Item work\stress_*.aac -ErrorAction SilentlyContinue
& .\work\test_aac.exe
if ($LASTEXITCODE -ne 0) { Write-Host 'FAILED test_aac'; exit 1 }
# every encoder stream must decode in ffmpeg without a single error
foreach ($f in Get-ChildItem work\stress_*.aac) {
    $log = & $Ffmpeg -v error -xerror -i $f.FullName -f null - 2>&1 | Where-Object { "$_" -notmatch 'Estimating duration' }
    if ($LASTEXITCODE -ne 0 -or $log) { Write-Host "FAILED ffmpeg $($f.Name): $log"; exit 1 }
}
# ffmpeg encoder streams (PNS off, so the output is deterministic) must match ffmpeg's decoder
& $Ffmpeg -v error -y -f lavfi -i "aevalsrc='0.3*sin(2*PI*440*t)+0.05*random(0)+0.5*lt(mod(t,0.5),0.005)*random(1)|0.3*sin(2*PI*3300*t*(1+t/4))+0.05*random(2)':s=48000:d=4" -f f32le work\ref.f32
& $Ffmpeg -v error -y -f f32le -ar 48000 -ac 2 -i work\ref.f32 -c:a aac -b:a 128k -aac_pns 0 work\ff.aac
& $Ffmpeg -v error -y -i work\ff.aac -f f32le work\ff.f32
& .\work\aac_cli.exe decode work\ff.aac work\own.f32
$line = & .\work\snr.exe work\ff.f32 work\own.f32 2 0
Write-Host "ffmpeg stream, own decoder vs ffmpeg decoder: $line"
if ([double]($line -split ' ')[3] -lt 100) { Write-Host 'FAILED decoder mismatch'; exit 1 }
Write-Host 'ALL TESTS PASSED'
