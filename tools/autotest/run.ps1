# Starts Arma with CBA, ACE, ACM Extended, the EFAK build and @efak_autotest. The test addon starts the
# test mission from the main menu by itself; the run waits for the test's last line in the RPT, copies
# the RPT next to this script and stops only the Arma it started. Own profile (EFAK_autotest), so the
# player's profile stays untouched.
# Arma stops simulating when minimized or covered, so (as the ACIES driver does) it is kept as a small
# always-on-top window in the bottom right corner, and the focus goes back to whatever had it.
# A window capture after 90 s goes to shot.jpg.
param([int]$Secs = 420, [switch]$Build, [string]$Profile = "EFAK_autotest", [switch]$NoAcme, [string]$Efak = '')
$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot
$repo = Resolve-Path "$here\..\.."
$root = "C:\SteamLibrary\steamapps\common\Arma 3"
$ws = "C:\SteamLibrary\steamapps\workshop\content\107410"
$capture = "C:\Users\Heda\GitHub Repos\Arma-ai\tools\autotest\capture.ps1"
if ($Build) { Push-Location $repo; hemtt build | Out-Null; Pop-Location }
python "$here\make_autotest.py" "$here\@efak_autotest" | Out-Null

if (-not ([System.Management.Automation.PSTypeName]'EfakWin').Type) {
    Add-Type @"
using System; using System.Runtime.InteropServices;
public static class EfakWin {
    public delegate bool EnumProc(IntPtr h, IntPtr l);
    [DllImport("user32.dll")] static extern bool EnumWindows(EnumProc f, IntPtr l);
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
    [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
    [DllImport("user32.dll")] static extern bool IsWindow(IntPtr h);
    [DllImport("user32.dll")] static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int cx, int cy, uint flags);
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] static extern bool SetForegroundWindow(IntPtr h);
    [DllImport("user32.dll")] static extern bool ClipCursor(IntPtr rect);
    [DllImport("user32.dll")] static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
    public static int Hide(uint pid, IntPtr previous, int x, int y, int w, int hgt) {
        int n = 0;
        EnumWindows((h, l) => { uint p; GetWindowThreadProcessId(h, out p);
            if (p == pid && IsWindowVisible(h)) { SetWindowPos(h, new IntPtr(-1), x, y, w, hgt, 0x0010); n++; }
            return true; }, IntPtr.Zero);
        uint fp; GetWindowThreadProcessId(GetForegroundWindow(), out fp);
        if (fp == pid) {
            ClipCursor(IntPtr.Zero);
            if (previous != IntPtr.Zero && IsWindow(previous)) {
                keybd_event(0x12, 0, 0, UIntPtr.Zero); keybd_event(0x12, 0, 2, UIntPtr.Zero);
                SetForegroundWindow(previous);
            }
        }
        return n;
    }
}
"@
}
Add-Type -AssemblyName System.Windows.Forms
$wa = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
$winW = 480; $winH = 300
$winX = $wa.Right - $winW; $winY = $wa.Bottom - $winH
$previousFocus = [EfakWin]::GetForegroundWindow()

$modList = @("$ws\450814997", "$ws\463939057")
if (-not $NoAcme) { $modList += "$ws\3749759934" }
if (-not $Efak) { $Efak = "$repo\.hemttout\build" }
$mods = ($modList + @($Efak,"$here\@efak_autotest")) -join ';'
$cmd = "`"$root\arma3_x64.exe`" `"-mod=$mods`" -name=$Profile -showScriptErrors -skipIntro -noSplash -window -noPause -noPauseAudio -filePatching `"-init=playMission['','\efak_autotest\missions\EFAKTest.VR']`""
$rptDir = "$env:LOCALAPPDATA\Arma 3"
$before = Get-Date
# 4 = SW_SHOWNOACTIVATE
$startup = New-CimInstance -ClassName Win32_ProcessStartup -ClientOnly -Property @{ShowWindow=[uint16]4}
$res = Invoke-CimMethod -ClassName Win32_Process -MethodName Create -Arguments @{CommandLine=$cmd; CurrentDirectory=$root; ProcessStartupInformation=$startup}
$armaPid = [uint32]$res.ProcessId
$rpt = $null
$shot = $false
$end = (Get-Date).AddSeconds($Secs)
while ((Get-Date) -lt $end) {
    Start-Sleep 2
    if (-not (Get-Process -Id $armaPid -ErrorAction SilentlyContinue)) { 'ARMA GONE'; break }
    [void][EfakWin]::Hide($armaPid, $previousFocus, $winX, $winY, $winW, $winH)
    if (-not $shot -and ((Get-Date) - $before).TotalSeconds -gt 90 -and (Test-Path $capture)) {
        $shot = $true
        try { & $capture -Out "$here\shot.jpg" | Out-Null } catch {}
    }
    if (-not $rpt) { $rpt = Get-ChildItem "$rptDir\Arma3_x64_*.rpt" | Where-Object { $_.LastWriteTime -gt $before } | Sort-Object LastWriteTime | Select-Object -Last 1 }
    if ($rpt -and (Select-String -Path $rpt.FullName -Pattern 'EFAK-TEST \d+ ok, \d+ FAIL' -Quiet)) { Start-Sleep 2; break }
}
Stop-Process -Id $armaPid -Force -ErrorAction SilentlyContinue
if ($rpt) {
    Copy-Item $rpt.FullName "$here\last.rpt" -Force
    Select-String -Path "$here\last.rpt" -Pattern 'EFAK-TEST|EFAK-AUTO|Error|error in expression|Script .* not found' | ForEach-Object { $_.Line }
} else { 'no RPT written' }
