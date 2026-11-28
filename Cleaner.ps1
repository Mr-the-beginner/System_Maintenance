$ErrorActionPreference = "Continue"

function Get-DiskSpace {
    return (Get-PSDrive -Name C).Free
}

function Convert-ToMB {
    param([long]$Bytes)
    return [math]::Round($Bytes / 1MB, 2)
}

function Remove-Files {
    param([string]$Pattern)

    $ExpandedPattern = [Environment]::ExpandEnvironmentVariables($Pattern)

    Write-Host "`nDeleting files matching: $ExpandedPattern" -ForegroundColor Cyan

    try {
        $Files = Get-Item -Path $ExpandedPattern -Force -ErrorAction SilentlyContinue

        foreach ($File in $Files) {
            try {
                Remove-Item -LiteralPath $File.FullName -Recurse -Force -ErrorAction Stop
                Write-Host "Deleted: $($File.FullName)" -ForegroundColor Green
            }
            catch {
                Write-Host "Error deleting $($File.FullName): $_" -ForegroundColor Red
            }
        }
    }
    catch {
        Write-Host "Error processing pattern: $ExpandedPattern" -ForegroundColor Red
    }
}


$Before = Get-DiskSpace

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "           WINDOWS CLEANUP TOOL"
Write-Host "==========================================" -ForegroundColor Cyan

Write-Host "`nDisk space before cleanup: $(Convert-ToMB $Before) MB"

$PatternsToDelete = @(

    # --- Windows Temp and Logs ---
    "C:/Windows/Temp/*",
    "%TEMP%/*",
    "%SystemRoot%/Prefetch/*",
    "%SystemRoot%/Memory.dmp",
    "%SystemRoot%/Minidump/*.dmp",
    "%SystemRoot%/SoftwareDistribution/Download/*",
    "%SystemRoot%/Installer/`$PatchCache`$/*",
    "%SystemRoot%/Installer/*",

    # --- Error Reports and Crash Dumps ---
    "%ALLUSERSPROFILE%/Microsoft/Windows/WER/ReportQueue/*",
    "%LOCALAPPDATA%/Microsoft/Windows/WER/ReportQueue/*",
    "%LOCALAPPDATA%/CrashDumps/*.dmp",

    # --- Windows Old (after update) ---
    "C:/Windows.old/*",

    # --- Explorer and Recent Items ---
    "%APPDATA%/Microsoft/Windows/Recent/*.lnk",
    "%LOCALAPPDATA%/Microsoft/Windows/Explorer/thumbcache_*.db",
    "%LOCALAPPDATA%/Microsoft/Windows/Explorer/*",

    # --- Browser Cache ---
    "%LOCALAPPDATA%/Google/Chrome/User Data/*Cache/*",
    "%LOCALAPPDATA%/Google/Chrome/User Data/Default/Code Cache/js/*",
    "%LOCALAPPDATA%/Google/Chrome/User Data/Crashpad/*",
    "%LOCALAPPDATA%/Microsoft/Edge/User Data/*Cache/*",
    "%LOCALAPPDATA%/BraveSoftware/Brave-Browser/User Data/*Cache/*",
    "%APPDATA%/Mozilla/Firefox/Profiles/*/cache2/entries/*",

    # --- App-specific Caches ---
    "%LOCALAPPDATA%/discord/Cache/*",
    "%LOCALAPPDATA%/discord/GPUCache/*",
    "%LOCALAPPDATA%/discord/Code Cache/js/*",
    "%APPDATA%/Microsoft/Teams/*",
    "%USERPROFILE%/AppData/Local/Packages/Microsoft.MSTeams_8wekyb3d8bbwe/LocalCache/Microsoft/MSTeams/*",
    "%PROGRAMFILES(X86)%/Steam/appcache/*",
    "%LOCALAPPDATA%/Steam/*",

    # --- Shader Cache (GPU) ---
    "%LOCALAPPDATA%/NVIDIA/DXCache/*",
    "%LOCALAPPDATA%/NVIDIA/GLCache/*",
    "%LOCALAPPDATA%/AMD/DxCache/*",
    "%LOCALAPPDATA%/AMD/GLCache/*",
    "%LOCALAPPDATA%/AMD/DxcCache/*",
    "%PROGRAMDATA%/Intel/ShaderCache/*",
    "%LOCALAPPDATA%/LocalLow/Intel/ShaderCache/*",

    # --- Visual Studio Dev Tools ---
    "%LOCALAPPDATA%/Microsoft/VisualStudio/*/ComponentModelCache/*",
    "%LOCALAPPDATA%/Microsoft/VisualStudio/Roslyn/*",

    # --- Office Logs ---
    "%LOCALAPPDATA%/Microsoft/Office/*",

    # --- Misc System/User Cache Files ---
    "%USERPROFILE%/CHKDSK.CHK",
    "%USERPROFILE%/AppData/Local/Microsoft/DirectX/*",
    "%USERPROFILE%/AppData/Local/Microsoft/Windows/UsrClass.dat",
    "%USERPROFILE%/AppData/Local/Intel/*",
    "%USERPROFILE%/AppData/Local/NVIDIA Corporation/*",
    "%USERPROFILE%/AppData/Local/AMD/*",
    "%USERPROFILE%/AppData/Local/Packages/Microsoft.Store_8wekyb3d8bbwe/LocalState/*",

    # --- Manifest Caches ---
    "%USERPROFILE%/AppData/Local/Microsoft/Windows/ManifestCache/*_blobs.bin",

    # --- Misc Logs ---
    "%USERPROFILE%/AppData/Local/Microsoft/*.log"
)

foreach ($Pattern in $PatternsToDelete) {
    Remove-Files -Pattern $Pattern
}

$After = Get-DiskSpace

$Delta = $After - $Before

Write-Host "`n==========================================" -ForegroundColor Cyan
Write-Host "              CLEANUP RESULTS"
Write-Host "==========================================" -ForegroundColor Cyan

Write-Host "Disk space before: $(Convert-ToMB $Before) MB"
Write-Host "Disk space after:  $(Convert-ToMB $After) MB"

if ($Delta -gt 0) {
    Write-Host "Space increased by: $(Convert-ToMB $Delta) MB" -ForegroundColor Green
}
elseif ($Delta -lt 0) {
    Write-Host "Space decreased by: $(Convert-ToMB (-$Delta)) MB" -ForegroundColor Red
}
else {
    Write-Host "No change in disk space."
}

Write-Host "`nCleanup completed." -ForegroundColor Cyan

Read-Host "Press Enter to exit"
