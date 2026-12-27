# Stop in Claude Code: the glow must go off and the approval must be gone. A made-up session log, the real border.
$job = "$PSScriptRoot\..\skills\take-the-mouse\job.ps1"; $tmp = Join-Path $env:TEMP "loomcursor-stop"; $bad = 0; $env:CLAUDE_CONFIG_DIR = $tmp
New-Item -ItemType Directory -Force "$tmp\projects\p" | Out-Null; $log = "$tmp\projects\p\mine.jsonl"; $grant = "$tmp\grant.json"
function Check($what, $good) { if ($good) { "ok   $what" } else { "FAIL $what"; $script:bad++ } }
function Row($type, $part) { @{ type = $type; message = @{ content = @($part) } } | ConvertTo-Json -Depth 5 -Compress }
$stop = Row "user" @{ type = "text"; text = "[Request interrupted by user for tool use]" }
Set-Content $log $stop      # an old Stop, from before this job
@{ apps = @("x"); session = "mine"; until = (Get-Date).AddMinutes(5).ToString("o") } | ConvertTo-Json | Set-Content $grant
$p = Start-Process pwsh -PassThru -WindowStyle Hidden -ArgumentList "-NoProfile", "-File", "`"$job`"", "-Border", "-Dir", "`"$tmp`""
try { Start-Sleep 4; Check "an earlier Stop does not count" ((Test-Path $grant) -and !$p.HasExited)
    Add-Content $log (Row "user" @{ type = "text"; text = "why does it say [Request interrupted by user]?" }), (Row "user" @{ type = "tool_result"; content = "[Request interrupted by user]" })
    Start-Sleep 2; Check "only talking about it does not count" (Test-Path $grant)
    Add-Content $log $stop; Start-Sleep 1; Check "Stop: approval gone within a second" (!(Test-Path $grant))
    $p.WaitForExit(4000) | Out-Null; Check "and the glow is gone" $p.HasExited
} finally { if (!$p.HasExited) { $p.Kill() }; Remove-Item $grant, $log -ErrorAction Ignore }
exit $bad
