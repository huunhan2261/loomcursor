# the real dialog, its buttons pressed through UI Automation, not with the mouse
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes
$job = "$PSScriptRoot\..\skills\take-the-mouse\job.ps1"; $tmp = Join-Path $env:TEMP "loomcursor-dialog"; $bad = 0; New-Item -ItemType Directory -Force $tmp | Out-Null; Remove-Item "$tmp\*.json", "$tmp\*.txt"
function Check($what, $good, $got) { if ($good) { "ok   $what" } else { "FAIL $what`: $got"; $script:bad++ } }
function Open($name, $wait) { Start-Process pwsh -PassThru -NoNewWindow -RedirectStandardOutput "$tmp\$name.txt" -ArgumentList "-NoProfile", "-File", "`"$job`"", "-Ask", "-App", "x", "-Why", "`"Self-check of LoomCursor. Please press nothing, it closes by itself.`"", "-Plan", "test", "-Changes", "Nothing.", "-Minutes", "1", "-WaitSeconds", $wait, "-Dir", "`"$tmp`"" }
function Press($p, $button) { $ae = [Windows.Automation.AutomationElement]; $end = (Get-Date).AddSeconds(15)
    while ((Get-Date) -lt $end) { $w = $ae::RootElement.FindFirst("Children", (New-Object Windows.Automation.PropertyCondition $ae::ProcessIdProperty, $p.Id))
        $b = if ($w) { $w.FindFirst("Descendants", (New-Object Windows.Automation.PropertyCondition $ae::NameProperty, $button)) }
        if ($b) { $b.GetCurrentPattern([Windows.Automation.InvokePattern]::Pattern).Invoke(); return }; Start-Sleep -Milliseconds 100 }; throw "no button $button" }
$p = Open "no" 4
try { Press $p "Show steps"; Start-Sleep 5; Check "reading the steps stops the countdown" (!$p.HasExited) "closed"
    Press $p "Don't allow"; $p.WaitForExit(5000) | Out-Null; $o = Get-Content "$tmp\no.txt" -Raw; Check "Don't allow: refused, no approval" ($o -like "refused*" -and !(Test-Path "$tmp\grant.json")) $o
} finally { if (!$p.HasExited) { $p.Kill() } }
$p = Open "away" 1
try { $p.WaitForExit(20000) | Out-Null; $o = Get-Content "$tmp\away.txt" -Raw; Check "no answer: allowed" ($o -like "approved (no answer*" -and (Test-Path "$tmp\grant.json")) $o
} finally { if (!$p.HasExited) { $p.Kill() }; & $job -Done -Dir $tmp | Out-Null }
exit $bad
