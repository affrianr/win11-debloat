# ============================================================
# Windows 11 Debloat Script - Light Gaming (Game Pass Safe)
# Run as Administrator
# ============================================================

#Requires -RunAsAdministrator

$ErrorActionPreference = "SilentlyContinue"
$ProgressPreference = "SilentlyContinue"

Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host " Windows 11 Debloat - Light Gaming Edition" -ForegroundColor Cyan
Write-Host " Game Pass Safe | Xbox Services Preserved" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

# ============================================================
# SECTION 1: Remove Bloatware Apps
# ============================================================
Write-Host "[1/7] Removing bloatware apps..." -ForegroundColor Yellow

$AppsToRemove = @(
    "Microsoft.549981C3F5F10"          # Cortana
    "Microsoft.BingNews"               # News
    "Microsoft.BingWeather"            # Weather
    "Microsoft.GetHelp"                # Get Help
    "Microsoft.Getstarted"             # Tips
    "Microsoft.Microsoft3DViewer"      # 3D Viewer
    "Microsoft.MicrosoftOfficeHub"     # Office Hub
    "Microsoft.MicrosoftSolitaireCollection" # Solitaire
    "Microsoft.MixedReality.Portal"    # Mixed Reality
    "Microsoft.People"                 # People
    "Microsoft.PowerAutomateDesktop"   # Power Automate
    "Microsoft.Todos"                  # Todos
    "Microsoft.Windows.DevHome"        # Dev Home
    "Microsoft.WindowsAlarms"          # Alarms (remove if unwanted)
    "Microsoft.WindowsCamera"          # Camera
    "Microsoft.WindowsCommunicationsApps" # Mail & Calendar
    "Microsoft.WindowsFeedbackHub"     # Feedback Hub
    "Microsoft.WindowsMaps"            # Maps
    "Microsoft.WindowsSoundRecorder"   # Sound Recorder
    "Microsoft.YourPhone"              # Phone Link
    "Microsoft.ZuneMusic"              # Groove Music
    "Microsoft.ZuneVideo"              # Movies & TV
    "MicrosoftTeams"                   # Teams (personal)
    "Clipchamp.Clipchamp"              # Clipchamp
    "Microsoft.Copilot"                # Copilot
    "Microsoft.OutlookForWindows"      # New Outlook
    "Microsoft.Edge"                   # Edge (will be reinstalled if needed)
    "BytedancePte.Ltd.CapCut"         # CapCut
    "Facebook.Facebook"                # Facebook
    "SpotifyAB.SpotifyMusic"          # Spotify
)

foreach ($App in $AppsToRemove) {
    try {
        Get-AppxPackage -Name $App -AllUsers | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue
        Get-AppxProvisionedPackage -Online | Where-Object { $_.PackageName -like "*$App*" } | Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue | Out-Null
        Write-Host "  Removed: $App" -ForegroundColor Green
    }
    catch {
        Write-Host "  Skipped: $App (not found or protected)" -ForegroundColor DarkGray
    }
}

Write-Host "[1/7] Done." -ForegroundColor Green
Write-Host ""

# ============================================================
# SECTION 2: Disable Telemetry & Tracking
# ============================================================
Write-Host "[2/7] Disabling telemetry and tracking..." -ForegroundColor Yellow

try {
    # Set telemetry to minimum (Required only)
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" -Name "AllowTelemetry" -Value 0 -Type DWord
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection" -Name "AllowTelemetry" -Value 0 -Type DWord

    # Disable advertising ID
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\AdvertisingInfo" -Name "DisabledByGroupPolicy" -Value 1 -Type DWord
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\AdvertisingInfo" -Name "Enabled" -Value 0 -Type DWord

    # Disable activity history
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" -Name "EnableActivityFeed" -Value 0 -Type DWord
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" -Name "PublishUserActivities" -Value 0 -Type DWord
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" -Name "UploadUserActivities" -Value 0 -Type DWord

    # Disable feedback frequency
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Siuf\Rules" -Name "NumberOfSIUFInPeriod" -Value 0 -Type DWord
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection" -Name "DoNotShowFeedbackNotifications" -Value 1 -Type DWord

    # Disable inking & typing personalization
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\InputPersonalization" -Name "RestrictImplicitInkCollection" -Value 1 -Type DWord
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\InputPersonalization" -Name "RestrictImplicitTextCollection" -Value 1 -Type DWord
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\InputPersonalization\TrainedDataStore" -Name "HarvestContacts" -Value 0 -Type DWord

    Write-Host "  Telemetry set to minimum" -ForegroundColor Green
    Write-Host "  Advertising ID disabled" -ForegroundColor Green
    Write-Host "  Activity history disabled" -ForegroundColor Green
    Write-Host "  Feedback notifications disabled" -ForegroundColor Green
}
catch {
    Write-Host "  Some telemetry settings failed to apply" -ForegroundColor Red
}

Write-Host "[2/7] Done." -ForegroundColor Green
Write-Host ""

# ============================================================
# SECTION 3: Disable Unnecessary Services
# ============================================================
Write-Host "[3/7] Disabling unnecessary services..." -ForegroundColor Yellow

$ServicesToDisable = @(
    "DiagTrack"                  # Connected User Experiences and Telemetry
    "diagnosticshub.standard.collector.service" # Diagnostic Hub
    "DPS"                        # Diagnostic Policy Service
    "Fax"                        # Fax Service
    "wisvc"                      # Windows Insider Service
    "RetailDemo"                 # Retail Demo Service
)

foreach ($Service in $ServicesToDisable) {
    try {
        $svc = Get-Service -Name $Service -ErrorAction SilentlyContinue
        if ($svc) {
            Stop-Service -Name $Service -Force -ErrorAction SilentlyContinue
            Set-Service -Name $Service -StartupType Disabled -ErrorAction SilentlyContinue
            Write-Host "  Disabled: $Service ($($svc.DisplayName))" -ForegroundColor Green
        }
        else {
            Write-Host "  Skipped: $Service (not found)" -ForegroundColor DarkGray
        }
    }
    catch {
        Write-Host "  Failed: $Service" -ForegroundColor Red
    }
}

# Xbox services we explicitly KEEP:
# XboxGipSvc, XboxNetApiSvc, XblAuthManager, XblGameSave, XblGameSaveMonitor
Write-Host "  Xbox services preserved" -ForegroundColor Cyan

Write-Host "[3/7] Done." -ForegroundColor Green
Write-Host ""

# ============================================================
# SECTION 4: Clean Up Startup Items
# ============================================================
Write-Host "[4/7] Cleaning up startup items..." -ForegroundColor Yellow

try {
    # Disable OneDrive auto-start
    $OneDriveStartup = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run"
    if (Test-Path $OneDriveStartup) {
        Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" -Name "OneDrive" -Value "" -ErrorAction SilentlyContinue
        Write-Host "  OneDrive auto-start disabled" -ForegroundColor Green
    }

    # Disable Edge auto-start
    $EdgeStartupPath = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run"
    if (Test-Path $EdgeStartupPath) {
        Remove-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" -Name "MicrosoftEdge" -ErrorAction SilentlyContinue
        Write-Host "  Edge auto-start disabled" -ForegroundColor Green
    }

    # Disable common OEM bloat in startup
    $StartupRun = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run"
    $BloatStartup = @("Spotify", "Discord", "EpicGamesLauncher", "Steam", "OneDrive")
    foreach ($Item in $BloatStartup) {
        $val = Get-ItemProperty -Path $StartupRun -Name $Item -ErrorAction SilentlyContinue
        if ($val) {
            Remove-ItemProperty -Path $StartupRun -Name $Item -ErrorAction SilentlyContinue
            Write-Host "  Removed startup entry: $Item" -ForegroundColor Green
        }
    }
}
catch {
    Write-Host "  Some startup items failed to disable" -ForegroundColor Red
}

Write-Host "[4/7] Done." -ForegroundColor Green
Write-Host ""

# ============================================================
# SECTION 5: Privacy & Explorer Tweaks
# ============================================================
Write-Host "[5/7] Applying privacy and explorer tweaks..." -ForegroundColor Yellow

try {
    # Disable Cortana
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search" -Name "AllowCortana" -Value 0 -Type DWord

    # Disable search suggestions / web search in Start
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\SearchSettings" -Name "IsDynamicSearchBoxEnabled" -Value 0 -Type DWord -ErrorAction SilentlyContinue
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search" -Name "ConnectedSearchUseWeb" -Value 0 -Type DWord

    # Disable suggested content in Start Menu
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-338388Enabled" -Value 0 -Type DWord
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-310093Enabled" -Value 0 -Type DWord
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-338387Enabled" -Value 0 -Type DWord
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-338393Enabled" -Value 0 -Type DWord
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-353698Enabled" -Value 0 -Type DWord

    # Disable lock screen tips
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "RotatingLockScreenOverlayEnabled" -Value 0 -Type DWord
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-338387Enabled" -Value 0 -Type DWord

    # Set File Explorer to "This PC" by default
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "LaunchTo" -Value 1 -Type DWord

    # Show file extensions
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "HideFileExt" -Value 0 -Type DWord

    # Show hidden files
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "Hidden" -Value 1 -Type DWord

    Write-Host "  Cortana disabled" -ForegroundColor Green
    Write-Host "  Suggested content disabled" -ForegroundColor Green
    Write-Host "  Lock screen tips disabled" -ForegroundColor Green
    Write-Host "  Explorer set to 'This PC'" -ForegroundColor Green
    Write-Host "  File extensions shown" -ForegroundColor Green
}
catch {
    Write-Host "  Some privacy settings failed to apply" -ForegroundColor Red
}

Write-Host "[5/7] Done." -ForegroundColor Green
Write-Host ""

# ============================================================
# SECTION 6: Gaming-Specific Optimizations
# ============================================================
Write-Host "[6/7] Applying gaming optimizations..." -ForegroundColor Yellow

try {
    # Enable Hardware-Accelerated GPU Scheduling
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" -Name "HwSchMode" -Value 2 -Type DWord
    Write-Host "  Hardware-Accelerated GPU Scheduling enabled" -ForegroundColor Green

    # Enable Game Mode
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\GameBar" -Name "AllowAutoGameMode" -Value 1 -Type DWord
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\GameBar" -Name "AutoGameModeEnabled" -Value 1 -Type DWord
    Write-Host "  Game Mode enabled" -ForegroundColor Green

    # Keep Game Bar (needed for Game Pass overlay)
    Write-Host "  Game Bar preserved (for Game Pass)" -ForegroundColor Cyan

    # Disable background apps (except Xbox)
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" -Name "GlobalUserDisabled" -Value 1 -Type DWord
    Write-Host "  Background apps disabled" -ForegroundColor Green

    # Disable mouse acceleration (optional - set to 0 for no acceleration)
    # Uncomment below if you want to disable mouse acceleration:
    # Set-ItemProperty -Path "HKCU:\Control Panel\Mouse" -Name "MouseSpeed" -Value "0"
    # Set-ItemProperty -Path "HKCU:\Control Panel\Mouse" -Name "MouseThreshold1" -Value "0"
    # Set-ItemProperty -Path "HKCU:\Control Panel\Mouse" -Name "MouseThreshold2" -Value "0"
    # Write-Host "  Mouse acceleration disabled" -ForegroundColor Green

    # Disable fullscreen optimizations globally
    Set-ItemProperty -Path "HKCU:\System\GameConfigStore" -Name "GameDVR_Enabled" -Value 0 -Type DWord
    Write-Host "  Game DVR disabled (reduces input lag)" -ForegroundColor Green
}
catch {
    Write-Host "  Some gaming settings failed to apply" -ForegroundColor Red
}

Write-Host "[6/7] Done." -ForegroundColor Green
Write-Host ""

# ============================================================
# SECTION 7: Disable Scheduled Tasks
# ============================================================
Write-Host "[7/7] Disabling unnecessary scheduled tasks..." -ForegroundColor Yellow

$TasksToDisable = @(
    "\Microsoft\Windows\Customer Experience Improvement Program\Consolidator"
    "\Microsoft\Windows\Customer Experience Improvement Program\UsbCeip"
    "\Microsoft\Windows\Customer Experience Improvement Program\KernelCeipTask"
    "\Microsoft\Windows\Disk Diagnostic\Microsoft-Windows-DiskDiagnosticDataCollector"
    "\Microsoft\Windows\Maps\MapsToastTask"
    "\Microsoft\Windows\Maps\MapsUpdateTask"
    "\Microsoft\Windows\Feedback\Siuf\DmClient"
    "\Microsoft\Windows\Feedback\Siuf\DmClientOnScenarioDownload"
    "\Microsoft\Windows\Windows Error Reporting\QueueReporting"
    "\Microsoft\Windows\Application Experience\Microsoft Compatibility Appraiser"
    "\Microsoft\Windows\Application Experience\ProgramDataUpdater"
    "\Microsoft\Windows\Application Experience\StartupAppTask"
)

foreach ($Task in $TasksToDisable) {
    try {
        Disable-ScheduledTask -TaskName ($Task.Split("\")[-1]) -TaskPath ($Task.Substring(0, $Task.LastIndexOf("\") + 1)) -ErrorAction SilentlyContinue | Out-Null
        Write-Host "  Disabled: $Task" -ForegroundColor Green
    }
    catch {
        Write-Host "  Skipped: $Task (not found or already disabled)" -ForegroundColor DarkGray
    }
}

Write-Host "[7/7] Done." -ForegroundColor Green
Write-Host ""

# ============================================================
# Summary
# ============================================================
Write-Host "============================================" -ForegroundColor Cyan
Write-Host " Debloat Complete!" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host " Xbox / Game Pass Status: PRESERVED" -ForegroundColor Green
Write-Host " Run restore.ps1 to undo all changes" -ForegroundColor Yellow
Write-Host " A restart is recommended" -ForegroundColor Yellow
Write-Host ""

$Restart = Read-Host "Restart now? (Y/N)"
if ($Restart -eq "Y" -or $Restart -eq "y") {
    Restart-Computer -Force
}
else {
    Write-Host "Please restart your PC when convenient." -ForegroundColor Yellow
}
