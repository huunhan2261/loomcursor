#Requires -Version 7.0
# Works one app on the main screen with the real mouse and keyboard. Only after the user said yes to this task (SKILL.md).
#   hand.ps1 -App notepad -Do "front notepad; click 900 540; wait 500; type hello; key {ENTER}; shot C:\x.png"
#   hand.ps1 -App "notepad,mspaint" -File steps.txt        one command per line, # = comment; needed when the text has a ";"
# Look (no input): shot file | list [part of name] (controls of the front window: name, type, middle x y) | wait ms | waitwin title part
# Act: front process | move x y [ms] | click [x y] | dbl [x y] | rclick [x y] | drag x y [ms] | wheel n | type text | key KEYS (SendKeys: {ENTER} {ESC} ^a)
# It starts when the PC has been idle for -Idle seconds. When someone moves the mouse it pauses, waits for the same quiet, puts the pointer and the window back
# and goes on ("paused" is printed). It gives up after -Wait seconds. It clicks and types only in the apps named in -App,
# and only while the approval of job.ps1 holds (job.ps1 -Done takes it away).
param([Parameter(Mandatory)][string]$App, [string]$Do, [string]$File, [int]$Idle = 5, [int]$Wait = 480)
$ErrorActionPreference = "Stop"
$apps = @($App -split "," | % Trim | ? { $_ })
$never = "pwsh", "powershell", "cmd", "WindowsTerminal", "OpenConsole", "conhost", "powershell_ise", "bash", "wsl*", "mintty", "alacritty", "wezterm*", "Code*", "Cursor", "Windsurf", "Antigravity*", "devenv", "idea64", "Tabby", "Hyper", "claude", "regedit", "consent"   # typing there would get round the permission checks
if ($bad = $apps | ? { $a = $_; $never | ? { $a -like $_ } }) { throw "not allowed: $bad" }
$lines = @($(if ($File) { Get-Content -LiteralPath $File } else { $Do -split ";\s*" }) | % { $_.Trim() } | ? { $_ -and $_[0] -ne "#" })
$look = "shot", "list", "wait", "waitwin"; $act = "front", "move", "click", "dbl", "rclick", "drag", "wheel", "type", "key"
foreach ($l in $lines) { if (($l -split " ")[0] -notin ($look + $act)) { throw "unknown: $l" }      # before anything is done, not halfway
    if ($l -match '^(move|drag|click|dbl|rclick|wheel|wait)\b' -and $l -notmatch '^((move|drag) \d+ \d+( \d+)?|(click|dbl|rclick)( \d+ \d+)?|wheel -?\d+|wait \d+)$') { throw "wrong numbers: $l" } }
$dir = "$env:LOCALAPPDATA\loomcursor"; $grant = "$dir\grant.json"; $acts = [bool]($lines | ? { ($_ -split " ")[0] -in $act })
if ($acts) { if (![IO.File]::Exists($grant)) { throw "not approved: job.ps1 -Ask first" }; $g = Get-Content -LiteralPath $grant -Raw | ConvertFrom-Json
    if ((Get-Date) -gt [datetime]$g.until) { throw "the approval has run out: job.ps1 -Ask again" }; if ($no = $apps | ? { $_ -notin $g.apps }) { throw "not approved for $no" } }
function Held { if ($acts -and ![IO.File]::Exists($grant)) { throw "the user stopped it: do not go on" } }
Add-Type -AssemblyName System.Windows.Forms, System.Drawing, UIAutomationClient, UIAutomationTypes
if (!("H" -as [type])) { Add-Type @"
using System; using System.Text; using System.Runtime.InteropServices;
public class H { public struct P { public int X, Y; } public struct LI { public uint n, t; }
[DllImport("user32.dll")] public static extern IntPtr SetThreadDpiAwarenessContext(IntPtr c);
[DllImport("user32.dll")] public static extern int GetSystemMetrics(int i);
[DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
[DllImport("user32.dll")] public static extern bool GetCursorPos(out P p);
[DllImport("user32.dll")] public static extern void mouse_event(uint f, int x, int y, int d, IntPtr e);
[DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
[DllImport("user32.dll", EntryPoint="SetForegroundWindow")] static extern bool Fore(IntPtr h); [DllImport("user32.dll")] static extern bool AttachThreadInput(uint a, uint b, bool on);
[DllImport("user32.dll")] static extern bool BringWindowToTop(IntPtr h); [DllImport("user32.dll")] static extern bool IsIconic(IntPtr h); [DllImport("user32.dll")] static extern bool ShowWindow(IntPtr h, int c); [DllImport("kernel32.dll")] static extern uint GetCurrentThreadId();
// Windows lets only the program in front hand the front over: join its input for a moment
public static bool SetForegroundWindow(IntPtr h) { uint p, me = GetCurrentThreadId(), t = GetWindowThreadProcessId(GetForegroundWindow(), out p); if (IsIconic(h)) ShowWindow(h, 9);
  bool j = t != 0 && t != me && AttachThreadInput(me, t, true); try { BringWindowToTop(h); return Fore(h); } finally { if (j) AttachThreadInput(me, t, false); } }
[DllImport("user32.dll")] public static extern IntPtr WindowFromPoint(P p);
[DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint p);
[DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
[DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
public delegate bool E(IntPtr h, IntPtr l); [DllImport("user32.dll")] public static extern bool EnumWindows(E e, IntPtr l);
[DllImport("user32.dll")] public static extern bool GetLastInputInfo(ref LI l);
public static double Idle() { var l = new LI(); l.n = 8; GetLastInputInfo(ref l); return ((uint)Environment.TickCount - l.t) / 1000.0; }
public static uint LastInput() { var l = new LI(); l.n = 8; GetLastInputInfo(ref l); return l.t; }
public static int Pid(IntPtr h) { uint p; GetWindowThreadProcessId(h, out p); return (int)p; }
public static bool Has(string t) { bool f = false; EnumWindows((h, l) => { if (IsWindowVisible(h)) { var s = new StringBuilder(300); GetWindowText(h, s, 300); if (s.ToString().Contains(t)) f = true; } return true; }, IntPtr.Zero); return f; } }
"@ }
[H]::SetThreadDpiAwarenessContext([IntPtr](-4)) | Out-Null      # real pixels: the numbers of a shot are the numbers to click
foreach ($l in $lines) { if ($l -match '^(move|drag|click|dbl|rclick) (\d+) (\d+)' -and ([long]$Matches[2] -ge [H]::GetSystemMetrics(0) -or [long]$Matches[3] -ge [H]::GetSystemMetrics(1))) { throw "outside the main screen: $l" } }
$pt = New-Object H+P; $script:fg = [IntPtr]::Zero
function Quiet { $end = (Get-Date).AddSeconds($Wait); while ([H]::Idle() -lt $Idle) { if ((Get-Date) -gt $end) { throw "the user is using the PC" }; Held; Start-Sleep -Milliseconds 100 }; Held }
if ($lines | ? { ($_ -split " ")[0] -in $act }) { Quiet }
function Here { [H]::GetCursorPos([ref]$pt) | Out-Null; $script:hx = $pt.X; $script:hy = $pt.Y }
# the last input was ours, unless the pointer is not where we left it
function Mine { [H]::GetCursorPos([ref]$pt) | Out-Null; if ([Math]::Abs($pt.X - $script:hx) + [Math]::Abs($pt.Y - $script:hy) -le 3) { $script:mine = [H]::LastInput() } }
function Free { Held; [H]::GetCursorPos([ref]$pt) | Out-Null; if ([Math]::Abs($pt.X - $script:hx) + [Math]::Abs($pt.Y - $script:hy) -gt 3) {
    if ([H]::LastInput() -eq $script:mine) {      # nobody touched anything: a program moved the pointer, not the user
        Write-Host "pointer jumped by $($pt.X - $script:hx) $($pt.Y - $script:hy) from $script:hx $script:hy without input ($([Math]::Round([H]::Idle(), 1)) s), put back: $l"; [H]::SetCursorPos($script:hx, $script:hy) | Out-Null; Here; return }
    if ($script:held) { throw "the mouse was moved during a drag: look and do the drag again" }
    $x = $script:hx; $y = $script:hy; $s = Get-Date; New-Item "$dir\paused" -Force | Out-Null; try { Quiet } finally { Remove-Item -LiteralPath "$dir\paused" -ErrorAction Ignore }
    if ($script:fg -ne [IntPtr]::Zero -and [H]::GetForegroundWindow() -ne $script:fg) { [H]::SetForegroundWindow($script:fg) | Out-Null; Start-Sleep -Milliseconds 400
        if ([H]::GetForegroundWindow() -ne $script:fg) { throw "another window is in front after the pause: look before going on" } }
    [H]::SetCursorPos($x, $y) | Out-Null; Here; Mine; Write-Host "paused $([int]((Get-Date) - $s).TotalSeconds) s, went on" } }
function Owner($h) { (Get-Process -Id ([H]::Pid($h))).ProcessName }
function Under { Free; $n = Owner ([H]::WindowFromPoint($pt)); if ($n -notin $apps) { throw "the pointer is over $n, not $App`: stopped" } }
function Front { Free; $n = Owner ([H]::GetForegroundWindow()); if ($n -notin $apps) { throw "$n is in front, not $App`: nothing typed" } }
function Go([int]$x, [int]$y, [int]$ms = 400) {
    Free; $a = $pt.X; $b = $pt.Y; $n = [Math]::Max(1, [int]($ms / 15))
    for ($i = 1; $i -le $n; $i++) { $k = $i / $n; $k = $k * $k * (3 - 2 * $k); [H]::SetCursorPos([int]($a + ($x - $a) * $k), [int]($b + ($y - $b) * $k)) | Out-Null; Here; Start-Sleep -Milliseconds 15; Free } }
function Btn([uint32]$d, [uint32]$u) { Under; [H]::mouse_event($d, 0, 0, 0, 0); Start-Sleep -Milliseconds 60; [H]::mouse_event($u, 0, 0, 0, 0); Start-Sleep -Milliseconds 20; Mine }
Here; Mine
foreach ($l in $lines) {
    $c, $arg = $l -split " ", 2; $v = @(if ($arg) { $arg -split " " }); if ($c -in $act) { Free; $script:fg = [H]::GetForegroundWindow() }
    if ($c -in "click", "dbl", "rclick" -and $v.Count -ge 2) { Go $v[0] $v[1]; Start-Sleep -Milliseconds 120 }
    switch ($c) {
        "move" { Go $v[0] $v[1] $(if ($v[2]) { $v[2] } else { 400 }) }
        "click" { Btn 2 4 } "rclick" { Btn 8 16 } "dbl" { Btn 2 4; Start-Sleep -Milliseconds 60; Btn 2 4 }
        "drag" { Under; [H]::mouse_event(2, 0, 0, 0, 0); $script:held = $true; try { Start-Sleep -Milliseconds 80; Mine; Go $v[0] $v[1] $(if ($v[2]) { $v[2] } else { 800 }); Under }
            catch { try { if ((Owner ([H]::GetForegroundWindow())) -in $apps) { [Windows.Forms.SendKeys]::SendWait("{ESC}"); Start-Sleep -Milliseconds 50 } } catch { }; throw }      # Escape calls the drag off, so nothing is dropped there
            finally { $script:held = $false; [H]::mouse_event(4, 0, 0, 0, 0); Start-Sleep -Milliseconds 20; Mine } }
        "wheel" { Under; [H]::mouse_event(0x800, 0, 0, [int]$v[0] * 120, 0); Start-Sleep -Milliseconds 20; Mine }
        "type" { foreach ($ch in $arg.ToCharArray()) { Front; [Windows.Forms.SendKeys]::SendWait($(if ("+^%~(){}[]".Contains($ch)) { "{$ch}" } else { "$ch" })); Start-Sleep -Milliseconds 30; Mine } }
        "key" { Front; [Windows.Forms.SendKeys]::SendWait($arg); Start-Sleep -Milliseconds 20; Mine }
        "wait" { Start-Sleep -Milliseconds $v[0] }
        "waitwin" { $end = (Get-Date).AddSeconds(50); while (![H]::Has($arg)) { if ((Get-Date) -gt $end) { throw "no window: $arg" }; Start-Sleep -Milliseconds 200 } }
        "front" { if ($arg -notin $apps) { throw "$arg is not in -App" }; $p = Get-Process $arg | ? MainWindowHandle -ne 0 | Select -First 1; if (!$p) { throw "$arg has no window" }; [H]::SetForegroundWindow($p.MainWindowHandle) | Out-Null; Start-Sleep -Milliseconds 400; Front }
        "shot" { $b = New-Object Drawing.Bitmap ([H]::GetSystemMetrics(0)), ([H]::GetSystemMetrics(1)); $g = [Drawing.Graphics]::FromImage($b); $g.CopyFromScreen(0, 0, 0, 0, $b.Size); $b.Save($arg); $g.Dispose(); $b.Dispose(); $arg }
        "list" { $h = [H]::GetForegroundWindow(); if ((Owner $h) -notin $apps) { $h = (Get-Process $apps -ErrorAction Ignore | ? MainWindowHandle -ne 0 | Select -First 1).MainWindowHandle }; if (!$h) { throw "$App has no window" }
            # everything in one request: quick in big windows, and a control that goes away meanwhile does no harm
            $ae = [Windows.Automation.AutomationElement]; $root = $ae::FromHandle($h); $cr = New-Object Windows.Automation.CacheRequest
            foreach ($prop in $ae::NameProperty, $ae::ControlTypeProperty, $ae::BoundingRectangleProperty, $ae::IsOffscreenProperty, $ae::IsEnabledProperty) { $cr.Add($prop) }
            $on = $cr.Activate(); try { $all = $root.FindAll("Descendants", [Windows.Automation.Condition]::TrueCondition) } finally { $on.Dispose() }
            foreach ($e in $all) { $i = $e.Cached; $r = $i.BoundingRectangle
                if ($i.Name -and !$i.IsOffscreen -and !$r.IsEmpty -and (!$arg -or $i.Name.Contains($arg, "OrdinalIgnoreCase"))) { "{0} | {1} | {2:0} {3:0}{4}" -f $i.Name, $i.ControlType.ProgrammaticName.Replace("ControlType.", ""), ($r.X + $r.Width / 2), ($r.Y + $r.Height / 2), $(if (!$i.IsEnabled) { " | disabled" }) } } }
    } }
