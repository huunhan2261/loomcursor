# a pretend PC: the pointer is nudged once, the window can change meanwhile
$skill = "$PSScriptRoot\..\skills\take-the-mouse"
Add-Type @"
using System; public class H { public struct P { public int X, Y; } public static int X, Y, Moves, NudgeAt = -1, Clicks; public static bool Steal, Back = true, Ghost, Foreign; public static string Log; static DateTime last = DateTime.MinValue; static IntPtr fg;
public static void Reset(int nudge, bool steal, bool back) { X = 100; Y = 100; Moves = 0; Clicks = 0; Log = ""; NudgeAt = nudge; Steal = steal; Back = back; last = DateTime.MinValue; fg = me; }
static IntPtr me = System.Diagnostics.Process.GetCurrentProcess().Handle, w1 = new IntPtr(1), w2 = new IntPtr(2);
public static IntPtr SetThreadDpiAwarenessContext(IntPtr c) { return c; }
public static bool SetCursorPos(int x, int y) { X = x; Y = y; if (++Moves == NudgeAt) { nudge = true; } return true; } static bool nudge;
public static bool GetCursorPos(out P p) { p.X = X; p.Y = Y; if (nudge && --count < 0) { nudge = false; count = 1; X += 50; if (!Ghost) last = DateTime.Now; if (Steal) fg = w2; p.X = X; } return true; } static int count = 1;
public static void mouse_event(uint f, int x, int y, int d, IntPtr e) { if (f == 2) Clicks++; Log += f == 2 ? "down " : "up "; } public static void Keys(string k) { Log += k + " "; } public static int GetSystemMetrics(int i) { return i == 0 ? 1920 : 1080; }
public static IntPtr GetForegroundWindow() { return fg; } public static bool SetForegroundWindow(IntPtr h) { if (Back) fg = h; return true; }
public static IntPtr WindowFromPoint(P p) { return Foreign && p.X > 250 ? w2 : w1; } public static int Pid(IntPtr h) { return h == w2 ? 0 : System.Diagnostics.Process.GetCurrentProcess().Id; }
public static double Idle() { return (DateTime.Now - last).TotalSeconds; } public static uint LastInput() { return (uint)(last.Ticks / 10000); } public static bool Has(string t) { return true; } }
"@
# this process is pwsh, which -App refuses: a copy of the script without that line, only here. Its keys go to the pretend PC too
$tmp = Join-Path $env:TEMP "loomcursor-pretend"; New-Item -ItemType Directory -Force $tmp | Out-Null; $h = "$tmp\hand.ps1"; $bad = 0
((Get-Content "$skill\hand.ps1" | ? { $_ -notlike 'if ($bad = *' }) -join "`n").Replace('$env:LOCALAPPDATA\loomcursor', $tmp).Replace('[Windows.Forms.SendKeys]::SendWait', '[H]::Keys') | Set-Content $h
@{ apps = @("pwsh"); until = (Get-Date).AddMinutes(5).ToString("o") } | ConvertTo-Json | Set-Content "$tmp\grant.json"
function Try2($what, $n, $steal, $back, $do, $want, $clicks) { [H]::Reset($n, $steal, $back); try { $o = (& $h -App pwsh -Do $do -Idle 1 6>&1) -join " "; if (!$o) { $o = "straight" } } catch { $o = "$_" }
    if ($o -like "*$want*" -and [H]::Clicks -eq $clicks -and ($clicks -eq 0 -or $do -like "drag*" -or ([H]::X -eq 300 -and [H]::Y -eq 200))) { "ok   $what" } else { "FAIL $what`: $o, $([H]::Clicks) clicks at $([H]::X) $([H]::Y)"; $script:bad++ } }
Try2 "no nudge: one click" -1 $false $true "click 300 200" "straight" 1
Try2 "nudged: waits, comes back, clicks the right place" 5 $false $true "click 300 200" "went on" 1
Try2 "nudged and another window in front: brings its window back" 5 $true $true "click 300 200" "went on" 1
Try2 "its window does not come back: no click" 5 $true $false "click 300 200" "another window is in front" 0
function Log($what, $want) { if ([H]::Log.Trim() -eq $want) { "ok   $what" } else { "FAIL $what`: $([H]::Log)"; $script:bad++ } }
Try2 "nudged in a drag: lets go and says so" 5 $false $true "drag 300 200" "during a drag" 1; Log "and calls the drag off first" "down {ESC} up"
Try2 "a drag inside the app" -1 $false $true "drag 300 200" "straight" 1; Log "and drops there" "down up"
[H]::Foreign = $true; Try2 "a drag into another app: stopped" -1 $false $true "drag 300 200" "not pwsh" 1; Log "and nothing dropped" "down {ESC} up"; [H]::Foreign = $false
Try2 "a point outside the screen: nothing done" -1 $false $true "click 300 200; click 1920 5" "outside the main screen" 0
[H]::Ghost = $true
Try2 "a program moves the pointer: no pause, right place" 5 $false $true "click 300 200" "without input" 1
Try2 "the same in a drag: goes on" 5 $false $true "drag 300 200" "without input" 1
[H]::Ghost = $false
$job = Start-ThreadJob { param($f) Start-Sleep -Milliseconds 700; [IO.File]::Delete($f) } -ArgumentList "$tmp\grant.json"
Try2 "approval taken away during the pause: no click" 5 $false $true "click 300 200" "the user stopped it" 0
$job | Wait-Job | Remove-Job; exit $bad
