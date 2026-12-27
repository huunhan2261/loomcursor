# Self-check without touching the mouse: refusals and the two commands that only look. The pause is tried on a pretend mouse, the dialog is shown for a few seconds.
$skill = "$PSScriptRoot\..\skills\take-the-mouse"
$real = "$skill\hand.ps1"; $bad = 0
# a copy that looks for its approval in a folder of the test, so the user's real approval is never touched
$tmp = Join-Path $env:TEMP "loomcursor-test"; New-Item -ItemType Directory -Force $tmp | Out-Null; $h = "$tmp\hand.ps1"; (Get-Content $real -Raw).Replace('$env:LOCALAPPDATA\loomcursor', $tmp) | Set-Content $h
function Grant($apps, $min) { @{ apps = @($apps); title = "test"; until = (Get-Date).AddMinutes($min).ToString("o") } | ConvertTo-Json | Set-Content "$tmp\grant.json" }
function Fails($what, [scriptblock]$b, $msg) { try { & $b | Out-Null; $e = "nothing" } catch { $e = "$_" }; if ($e -like "*$msg*") { "ok   $what" } else { "FAIL $what`: $e"; $script:bad++ } }
Fails "terminal refused" { & $h -App pwsh -Do "wait 1" } "not allowed"
Fails "editor refused" { & $h -App "Antigravity IDE" -Do "wait 1" } "not allowed"
Fails "unknown command stops before any other" { & $h -App notepad -Do "move 1 1; clik 5 5" } "unknown: clik"
foreach ($l in "click 300,200", "click 300", "click 300  200", "drag 300", "move -5 9", "wheel", "wait x") { Fails "wrong numbers: $l" { & $h -App notepad -Do "move 1 1; $l" } "wrong numbers: $l" }
Fails "Visual Studio refused" { & $h -App devenv -Do "wait 1" } "not allowed"
Fails "dialog without -Changes" { & "$skill\job.ps1" -Ask -App x -Why "To test." -Plan "1. a" -Minutes 5 -Picture "$tmp\dialog.png" } "-Changes"
Remove-Item "$tmp\grant.json" -ErrorAction Ignore
Fails "no approval" { & $h -App nosuchapp -Do "click" } "not approved"
Grant "nosuchapp" -1
Fails "approval run out" { & $h -App nosuchapp -Do "click" } "run out"
Grant "nosuchapp" 5
Fails "another app than approved" { & $h -App notepad -Do "click" } "not approved for notepad"
Fails "app not agreed" { & $h -App nosuchapp -Do "front mspaint" -Idle 0 } "not in -App"
Fails "typing into another app" { & $h -App nosuchapp -Do "type x" -Idle 0 } "nothing typed"
Fails "clicking on another app" { & $h -App nosuchapp -Do "click" -Idle 0 } "stopped"
Fails "list without the app" { & $h -App nosuchapp -Do "wait 1; list" } "has no window"
& "$skill\job.ps1" -Done -Dir $tmp | Out-Null; if (Test-Path "$tmp\grant.json") { "FAIL done"; $bad++ } else { "ok   done takes the approval away" }
foreach ($min in 8, 45, 90) { $f = "$tmp\dialog.png"; & "$skill\job.ps1" -Ask -App x -Why "To test." -Plan "1. a" -Changes "Nothing." -Minutes $min -Theme dark -Picture $f | Out-Null; if ((Test-Path $f) -and (Get-Item $f).Length -gt 5000) { "ok   dialog, $min min" } else { "FAIL dialog, $min min"; $bad++ }; Remove-Item -LiteralPath $f -ErrorAction Ignore }
foreach ($c in @("other", $true), @("mine", $false)) { @{ apps = @("x"); session = "mine"; until = (Get-Date).AddMinutes(5).ToString("o") } | ConvertTo-Json | Set-Content "$tmp\grant.json"
    @{ session_id = $c[0] } | ConvertTo-Json | pwsh -NoProfile -File "$skill\job.ps1" -SessionEnd -Dir $tmp | Out-Null
    if ((Test-Path "$tmp\grant.json") -eq $c[1]) { "ok   session `"$($c[0])`" ends" } else { "FAIL session $($c[0]) ends"; $bad++ } }
$f = Join-Path $env:TEMP "loomcursor-test.png"; & $h -App nosuchapp -Do "shot $f" | Out-Null
if ((Get-Item $f).Length -gt 1000) { "ok   shot" } else { "FAIL shot"; $bad++ }; Remove-Item -LiteralPath $f
"test_pause", "test_dialog", "test_stop" | % -Parallel { $o = pwsh -NoProfile -File "$using:PSScriptRoot\$_.ps1"; [pscustomobject]@{ o = $o; bad = $LASTEXITCODE } } | % { $_.o; $bad += $_.bad }; exit $bad
