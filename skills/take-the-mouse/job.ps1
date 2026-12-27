#Requires -Version 7.0
# The user's approval and the sign that the PC is in use. hand.ps1 refuses to act without the approval written here.
#   job.ps1 -Ask -App "notepad" -Why "To print the 12 reports to PDF." -Plan "1. ...`n2. ..." -Changes "Creates 12 PDFs in ..." -Minutes 7      asks; allows itself after 15 s when nobody presses a button; then the border shows
#   job.ps1 -Done            gives the PC back: border off, approval gone
#   Stop or Esc in Claude Code does the same: the border sees it in the session's log
#   job.ps1 -SessionEnd      the same from the plugin hook, only if the session that ends is the one that asked
# The dialog and the border never take the focus, and screenshots and recordings do not show the border.
param([switch]$Ask, [switch]$Done, [switch]$SessionEnd, [switch]$Border, [string]$App, [string]$Why, [string]$Plan, [string]$Changes, [int]$Minutes,
    [int]$WaitSeconds = 15, [string]$Picture, [string]$Theme, [string]$Dir = "$env:LOCALAPPDATA\loomcursor")
$ErrorActionPreference = "Stop"; $grant = "$Dir\grant.json"; $paused = "$Dir\paused"
if ($SessionEnd) { if (![IO.File]::Exists($grant)) { return }; $s = ([Console]::In.ReadToEnd() | ConvertFrom-Json).session_id
    if (!$s -or (Get-Content -LiteralPath $grant -Raw | ConvertFrom-Json).session -ne $s) { return }; $Done = $true }
if ($Done) { Remove-Item -LiteralPath $grant, $paused -ErrorAction Ignore; "done"; return }
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
if (!("W" -as [type])) { Add-Type @"
using System; using System.Runtime.InteropServices; public class W {
[DllImport("user32.dll")] static extern int GetWindowLong(IntPtr h, int i); [DllImport("user32.dll")] static extern int SetWindowLong(IntPtr h, int i, int v);
[DllImport("user32.dll")] public static extern bool SetWindowDisplayAffinity(IntPtr h, uint a);
public static void Style(IntPtr h, bool through) { SetWindowLong(h, -20, GetWindowLong(h, -20) | 0x08000000 | 0x80 | (through ? 0x20 : 0)); } }
"@ }
function Window($xaml) { [Windows.Markup.XamlReader]::Parse($xaml.Replace("<Window ", '<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml" WindowStyle="None" AllowsTransparency="True" Background="Transparent" Topmost="True" ShowActivated="False" ShowInTaskbar="False" ResizeMode="NoResize" ')) }
function Handle($w) { (New-Object Windows.Interop.WindowInteropHelper $w).EnsureHandle() }
if ($Ask) {
    if (!$App -or !$Why -or !$Plan -or !$Changes -or !$Minutes) { throw "-App, -Why, -Plan, -Changes and -Minutes are needed" }
    $limit = [Math]::Max(30, $Minutes * 3)
    if (!$Theme) { $Theme = $(if ((Get-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize -ErrorAction Ignore).AppsUseLightTheme -eq 0) { "dark" } else { "light" }) }
    $bg, $sub, $line, $ink, $soft, $go, $goInk = $(if ($Theme -eq "dark") { "#1F2523", "#29302D", "#38413D", "#F1F5F3", "#A3B0AA", "#7FD3A9", "#0D2118" } else { "#FFFFFF", "#F3F5F4", "#E3E7E5", "#16201C", "#5A6660", "#256B4D", "#FFFFFF" })
    # a clock with the time the job takes marked on it
    function Pt($min, $r) { $n = $min / 30 * [Math]::PI; "$([Math]::Round(70 + $r * [Math]::Sin($n), 2)),$([Math]::Round(70 - $r * [Math]::Cos($n), 2))" }
    $ticks = (0..11 | % { "M$(Pt ($_ * 5) 58) L$(Pt ($_ * 5) $(if ($_ % 3) { 53 } else { 49 }))" }) -join " "
    $w = Window @"
<Window Width="580" SizeToContent="Height" Title="Claude" FontFamily="Segoe UI Variable Text, Segoe UI" TextOptions.TextFormattingMode="Display"><Window.Resources><Style TargetType="TextBlock"><Setter Property="TextWrapping" Value="Wrap"/><Setter Property="FontSize" Value="13"/><Setter Property="LineHeight" Value="19"/><Setter Property="Foreground" Value="$ink"/></Style>
<Style TargetType="Button"><Setter Property="Height" Value="44"/><Setter Property="FontSize" Value="14"/><Setter Property="FontWeight" Value="SemiBold"/><Setter Property="Padding" Value="20,0"/><Setter Property="Cursor" Value="Hand"/><Setter Property="Background" Value="$sub"/><Setter Property="Foreground" Value="$ink"/>
<Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button"><Border x:Name="b" Background="{TemplateBinding Background}" Padding="{TemplateBinding Padding}" CornerRadius="10"><TextBlock Text="{TemplateBinding Content}" FontSize="{TemplateBinding FontSize}" Foreground="{TemplateBinding Foreground}" HorizontalAlignment="Center" VerticalAlignment="Center"/></Border><ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Opacity" Value=".86"/></Trigger></ControlTemplate.Triggers></ControlTemplate></Setter.Value></Setter></Style></Window.Resources>
<Grid><Border Margin="40" Background="$bg" CornerRadius="20"><Border.Effect><DropShadowEffect BlurRadius="40" ShadowDepth="10" Direction="270" Opacity=".28"/></Border.Effect></Border>
<Border Margin="40" Background="$bg" BorderBrush="$line" BorderThickness="1" CornerRadius="20"><StackPanel Margin="25">
<Grid><Grid.ColumnDefinitions><ColumnDefinition Width="140"/><ColumnDefinition Width="26"/><ColumnDefinition/></Grid.ColumnDefinitions>
<StackPanel VerticalAlignment="Center"><Canvas Width="140" Height="140"><Ellipse Canvas.Left="4" Canvas.Top="4" Width="132" Height="132" Fill="$sub"/><Path Data="$ticks" Stroke="$soft" StrokeThickness="1.5" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/><Path x:Name="k" Fill="$go"/><Ellipse Canvas.Left="65" Canvas.Top="65" Width="10" Height="10" Fill="$ink"/></Canvas>
<TextBlock x:Name="d" FontFamily="Segoe UI Variable Display, Segoe UI" FontSize="18" LineHeight="24" FontWeight="SemiBold" TextAlignment="Center" Margin="0,10,0,0"/><TextBlock x:Name="e" Foreground="$soft" TextAlignment="Center"/></StackPanel>
<StackPanel Grid.Column="2" VerticalAlignment="Center"><TextBlock x:Name="t" FontFamily="Segoe UI Variable Display, Segoe UI" FontSize="19" LineHeight="25" FontWeight="SemiBold"/>
<TextBlock x:Name="y" FontSize="14" LineHeight="20" Margin="0,12,0,12"/><ScrollViewer MaxHeight="140" VerticalScrollBarVisibility="Auto"><TextBlock x:Name="c" Foreground="$soft"/></ScrollViewer><TextBlock x:Name="m" Foreground="$soft" Margin="0,12,0,0"/></StackPanel></Grid>
<ScrollViewer x:Name="ps" Visibility="Collapsed" MaxHeight="220" VerticalScrollBarVisibility="Auto" Margin="0,20,0,0"><TextBlock x:Name="p"/></ScrollViewer>
<DockPanel Margin="0,22,0,0" LastChildFill="False"><Button x:Name="more" Content="Show steps" Background="Transparent" Foreground="$soft" FontSize="13" Padding="0"/><Button x:Name="yes" DockPanel.Dock="Right" Content="Allow" MinWidth="120" Background="$go" Foreground="$goInk"/><Button x:Name="no" DockPanel.Dock="Right" Content="Don't allow" Margin="0,0,10,0"/></DockPanel></StackPanel></Border></Grid></Window>
"@
    $w.FindName("t").Text = "Claude needs your mouse and keyboard in $(($App -split "," | % Trim) -join ", ")"; $w.FindName("y").Text = $Why; $w.FindName("d").Text = "About $Minutes min"; $w.FindName("p").Text = $Plan; $w.FindName("c").Text = $Changes
    $w.FindName("m").Text = "Takes screenshots, ends after $limit min. Nudge the mouse to pause. To stop, press Stop or Esc in Claude Code. Starts by itself in $WaitSeconds s. Need time to read? Press Show steps, that stops the countdown."; $w.FindName("yes").Content = "Allow ($WaitSeconds)"
    # the dialog can wait for minutes, so the clock moves on with the real time
    $clock = { $n = Get-Date; $from = $n.Minute; $len = [Math]::Min($Minutes, 59.9)
        $w.FindName("k").Data = [Windows.Media.Geometry]::Parse("M70,70 L$(Pt $from 60) A60,60 0 $([int]($len -gt 30)) 1 $(Pt ($from + $len) 60) Z"); $w.FindName("e").Text = "Done by $($n.AddMinutes($Minutes).ToString("HH:mm"))" }
    & $clock; $ct = New-Object Windows.Threading.DispatcherTimer; $ct.Interval = [TimeSpan]::FromSeconds(10); $ct.Add_Tick($clock); $ct.Start()
    # no answer = the user is away: go on. Whoever opens the steps is there, so then the dialog waits for a button
    $script:left = $WaitSeconds; $script:here = $false
    $w.FindName("more").Add_Click({ if (!$script:here) { $script:here = $true; $script:left = 540; $w.FindName("yes").Content = "Allow" }; $s = $w.FindName("ps"); $open = $s.Visibility -eq "Visible"; $s.Visibility = $(if ($open) { "Collapsed" } else { "Visible" }); $w.FindName("more").Content = $(if ($open) { "Show steps" } else { "Hide steps" }) })
    $w.Add_SizeChanged({ $r = [Windows.SystemParameters]::WorkArea; $w.Left = $r.Left + ($r.Width - $w.ActualWidth) / 2; $w.Top = $r.Top + ($r.Height - $w.ActualHeight) / 2 })
    if ($Picture) { $b = $w.Content; $w.Content = $null; $b.Resources = $w.Resources; [Windows.Documents.TextElement]::SetFontFamily($b, $w.FontFamily); $b.Measure((New-Object Windows.Size 580, 2000)); $b.Arrange((New-Object Windows.Rect 0, 0, 580, $b.DesiredSize.Height)); $b.UpdateLayout()
        $r = New-Object Windows.Media.Imaging.RenderTargetBitmap 870, ([int]($b.DesiredSize.Height * 1.5)), 144, 144, ([Windows.Media.PixelFormats]::Pbgra32); $r.Render($b)
        $e = New-Object Windows.Media.Imaging.PngBitmapEncoder; $e.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($r)); $s = [IO.File]::Create($Picture); $e.Save($s); $s.Close(); $Picture; return }
    $script:ok = $script:late = $false; $w.FindName("yes").Add_Click({ $script:ok = $true; $w.Close() }); $w.FindName("no").Add_Click({ $w.Close() })
    [W]::Style((Handle $w), $false); $tm = New-Object Windows.Threading.DispatcherTimer; $tm.Interval = [TimeSpan]::FromSeconds(1)
    $tm.Add_Tick({ if (--$script:left -le 0) { $tm.Stop(); $script:late = $true; $script:ok = !$script:here; $w.Close() } elseif (!$script:here) { $w.FindName("yes").Content = "Allow ($script:left)" } }); $tm.Start()
    $w.ShowDialog() | Out-Null; $tm.Stop(); $ct.Stop()
    if (!$script:ok) { $(if ($script:late) { "no answer: not approved" } else { "refused" }); return }
    New-Item -ItemType Directory -Force $Dir | Out-Null; Remove-Item -LiteralPath $paused -ErrorAction Ignore
    @{ apps = @($App -split "," | % Trim); title = $Why; session = $env:CLAUDE_CODE_SESSION_ID; until = (Get-Date).AddMinutes($limit).ToString("o") } | ConvertTo-Json | Set-Content -LiteralPath $grant
    Start-Process pwsh -WindowStyle Hidden -ArgumentList "-NoProfile", "-File", "`"$PSCommandPath`"", "-Border", "-Dir", "`"$Dir`""
    "approved$(if ($script:late) { " (no answer, the user is away)" }): $App, until $((Get-Date).AddMinutes($limit).ToString("HH:mm"))"; return
}
if ($Border) {
    if (![IO.File]::Exists($grant)) { return }; $g = Get-Content -LiteralPath $grant -Raw | ConvertFrom-Json; $until = [datetime]$g.until
    # Claude Code kills hand.ps1 on Stop but tells no hook, and Claude cannot clean up any more: read it from the log of the session that asked
    # shortcut: the log is not a documented format; if it changes, the border stays until -Done or the time runs out
    $log = if ($g.session) { Get-ChildItem "$($env:CLAUDE_CONFIG_DIR ?? "$HOME\.claude")\projects\*\$($g.session).jsonl" -ErrorAction Ignore | Select -First 1 }; $script:pos = $log.Length
    function Stopped { if (!$log) { return $false }
        $s = [IO.File]::Open($log.FullName, "Open", "Read", "ReadWrite, Delete"); try { if ($s.Length -le $script:pos) { return $false }; $s.Position = $script:pos; $b = (New-Object IO.BinaryReader $s).ReadBytes($s.Length - $script:pos) } finally { $s.Dispose() }
        $end = [Array]::LastIndexOf($b, [byte]10) + 1; $script:pos += $end      # only whole lines
        foreach ($l in [Text.Encoding]::UTF8.GetString($b, 0, $end).Split("`n")) { if ($l.Contains("[Request interrupted by user")) { $o = $l | ConvertFrom-Json
            if ($o.type -eq "user" -and ($o.message.content | ? { $_.type -eq "text" -and "$($_.text)".StartsWith("[Request interrupted by user") })) { return $true } } }
        $false }
    # one blurred line round the screen: a soft glow, no hard edge and no seams in the corners
    $f = Window "<Window Left='0' Top='0' Width='$([Windows.SystemParameters]::PrimaryScreenWidth)' Height='$([Windows.SystemParameters]::PrimaryScreenHeight)' IsHitTestVisible='False'><Grid x:Name='g' Opacity='0'><Rectangle Margin='-12' Stroke='#6EE7B7' StrokeThickness='20' RadiusX='26' RadiusY='26'><Rectangle.Effect><BlurEffect Radius='34'/></Rectangle.Effect></Rectangle></Grid></Window>"
    function Fade($to) { if ($script:now -ne $to) { $script:now = $to; $f.FindName("g").BeginAnimation([Windows.UIElement]::OpacityProperty, (New-Object Windows.Media.Animation.DoubleAnimation $to, ([Windows.Duration][TimeSpan]::FromMilliseconds(500)))) } }
    [W]::Style((Handle $f), $true); [W]::SetWindowDisplayAffinity((Handle $f), 0x11) | Out-Null
    $tick = { try { if (Stopped) { Remove-Item -LiteralPath $grant, $paused -ErrorAction Ignore } } catch { }
        if (![IO.File]::Exists($grant) -or (Get-Date) -gt $until) { if ($script:now -eq 0) { if (++$script:out -gt 2) { [Windows.Threading.Dispatcher]::CurrentDispatcher.InvokeShutdown() } }; Fade 0; return }
        Fade $(if ([IO.File]::Exists($paused)) { .3 } else { .8 }) }
    & $tick; $f.Show(); $tm = New-Object Windows.Threading.DispatcherTimer; $tm.Interval = [TimeSpan]::FromMilliseconds(300); $tm.Add_Tick($tick); $tm.Start(); [Windows.Threading.Dispatcher]::Run()
}
