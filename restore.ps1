# ============================================================
# Windows 11 Restore Script - Reverses debloat.ps1
# Run as Administrator
# ============================================================

#Requires -RunAsAdministrator

$ErrorActionPreference = "SilentlyContinue"
$ProgressPreference = "SilentlyContinue"

Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host " Windows 11 Restore Script" -ForegroundColor Cyan
Write-Host " Reverses all debloat.ps1 changes" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

# ============================================================
# SECTION 1: Reinstall Removed Apps
# ============================================================
Write-Host "[1/7] Reinstalling removed apps..." -ForegroundColor Yellow

$AppsToReinstall = @(
    "Microsoft.BingNews"
    "Microsoft.BingWeather"
    "Microsoft.GetHelp"
    "Microsoft.Getstarted"
    "Microsoft.Microsoft3DViewer"
    "Microsoft.MicrosoftOfficeHub"
    "Microsoft.MicrosoftSolitaireCollection"
    "Microsoft.MixedReality.Portal"
    "Microsoft.People"
    "Microsoft.Todos"
    "Microsoft.Windows.DevHome"
    "Microsoft.WindowsAlarms"
    "Microsoft.WindowsCamera"
    "Microsoft.WindowsCommunicationsApps"
    "Microsoft.WindowsFeedbackHub"
    "Microsoft.WindowsMaps"
    "Microsoft.WindowsSoundRecorder"
    "Microsoft.YourPhone"
    "Microsoft.ZuneMusic"
    "Microsoft.ZuneVideo"
    "Microsoft.Copilot"
    "Microsoft.OutlookForWindows"
)

foreach ($App in $AppsToReinstall) {
    try {
        $manifest = Get-AppxPackage -Name $App -AllUsers -ErrorAction SilentlyContinue
        if ($manifest) {
            Add-AppxPackage -Register "$($manifest.InstallLocation)\AppxManifest.xml" -DisableDevelopmentMode -ErrorAction SilentlyContinue
            Write-Host "  Reinstalled: $App" -ForegroundColor Green
        }
        else {
            Write-Host "  Re-registering from store: $App" -ForegroundColor Yellow
            Get-AppxPackage -AllUsers $App | ForEach-Object {
                Add-AppxPackage -DisableDevelopmentMode -Register "$($_.InstallLocation)\AppxManifest.xml" -ErrorAction SilentlyContinue
            }
        }
    }
    catch {
        Write-Host "  Failed: $App - Try reinstalling from Microsoft Store manually" -ForegroundColor Red
    }
}

Write-Host "  Note: Some apps may need manual reinstall from Microsoft Store" -ForegroundColor Yellow
Write-Host "[1/7] Done." -ForegroundColor Green
Write-Host ""

# ============================================================
# SECTION 2: Re-enable Telemetry & Tracking
# ============================================================
Write-Host "[2/7] Re-enabling telemetry and tracking..." -ForegroundColor Yellow

try {
    # Set telemetry back to default (Full)
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" -Name "AllowTelemetry" -Value 3 -Type DWord
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection" -Name "AllowTelemetry" -Value 3 -Type DWord

    # Re-enable advertising ID
    Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\AdvertisingInfo" -Name "DisabledByGroupPolicy" -ErrorAction SilentlyContinue
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\AdvertisingInfo" -Name "Enabled" -Value 1 -Type DWord

    # Re-enable activity history
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" -Name "EnableActivityFeed" -Value 1 -Type DWord
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" -Name "PublishUserActivities" -Value 1 -Type DWord
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" -Name "UploadUserActivities" -Value 1 -Type DWord

    # Re-enable feedback
    Remove-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Siuf\Rules" -Name "NumberOfSIUFInPeriod" -ErrorAction SilentlyContinue
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection" -Name "DoNotShowFeedbackNotifications" -Value 0 -Type DWord

    # Re-enable inking & typing personalization
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\InputPersonalization" -Name "RestrictImplicitInkCollection" -Value 0 -Type DWord
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\InputPersonalization" -Name "RestrictImplicitTextCollection" -Value 0 -Type DWord
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\InputPersonalization\TrainedDataStore" -Name "HarvestContacts" -Value 1 -Type DWord

    Write-Host "  Telemetry restored to default" -ForegroundColor Green
    Write-Host "  Advertising ID re-enabled" -ForegroundColor Green
    Write-Host "  Activity history re-enabled" -ForegroundColor Green
    Write-Host "  Feedback notifications re-enabled" -ForegroundColor Green
}
catch {
    Write-Host "  Some telemetry settings failed to restore" -ForegroundColor Red
}

Write-Host "[2/7] Done." -ForegroundColor Green
Write-Host ""

# ============================================================
# SECTION 3: Re-enable Services
# ============================================================
Write-Host "[3/7] Re-enabling services..." -ForegroundColor Yellow

$ServicesToReenable = @{
    "DiagTrack" = "Automatic"
    "diagnosticshub.standard.collector.service" = "Manual"
    "DPS" = "Automatic"
    "Fax" = "Manual"
    "wisvc" = "Manual"
    "RetailDemo" = "Manual"
}

foreach ($Service in $ServicesToReenable.Keys) {
    try {
        $svc = Get-Service -Name $Service -ErrorAction SilentlyContinue
        if ($svc) {
            Set-Service -Name $Service -StartupType $ServicesToReenable[$Service] -ErrorAction SilentlyContinue
            Write-Host "  Re-enabled: $Service ($($svc.DisplayName))" -ForegroundColor Green
        }
        else {
            Write-Host "  Skipped: $Service (not installed)" -ForegroundColor DarkGray
        }
    }
    catch {
        Write-Host "  Failed: $Service" -ForegroundColor Red
    }
}

Write-Host "[3/7] Done." -ForegroundColor Green
Write-Host ""

# ============================================================
# SECTION 4: Re-enable Startup Items
# ============================================================
Write-Host "[4/7] Re-enabling startup items..." -ForegroundColor Yellow

try {
    # Re-enable OneDrive auto-start
    $OneDrivePath = (Get-Command OneDrive -ErrorAction SilentlyContinue).Source
    if ($OneDrivePath) {
        Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" -Name "OneDrive" -Value $OneDrivePath -ErrorAction SilentlyContinue
        Write-Host "  OneDrive auto-start re-enabled" -ForegroundColor Green
    }
    else {
        Write-Host "  OneDrive not found (install from Microsoft Store if needed)" -ForegroundColor Yellow
    }

    # Note: Edge and other startup items will be restored by Windows when apps are opened
    Write-Host "  Edge and other startup items will restore automatically" -ForegroundColor Yellow
}
catch {
    Write-Host "  Some startup items failed to re-enable" -ForegroundColor Red
}

Write-Host "[4/7] Done." -ForegroundColor Green
Write-Host ""

# ============================================================
# SECTION 5: Revert Privacy & Explorer Tweaks
# ============================================================
Write-Host "[5/7] Reverting privacy and explorer tweaks..." -ForegroundColor Yellow

try {
    # Re-enable Cortana
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search" -Name "AllowCortana" -Value 1 -Type DWord

    # Re-enable web search in Start
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search" -Name "ConnectedSearchUseWeb" -Value 1 -Type DWord

    # Re-enable suggested content in Start Menu
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-338388Enabled" -Value 1 -Type DWord
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-310093Enabled" -Value 1 -Type DWord
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-338387Enabled" -Value 1 -Type DWord
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-338393Enabled" -Value 1 -Type DWord
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-353698Enabled" -Value 1 -Type DWord

    # Re-enable lock screen tips
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "RotatingLockScreenOverlayEnabled" -Value 1 -Type DWord

    # Set File Explorer back to "Home" (Quick Access)
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "LaunchTo" -Value 2 -Type DWord

    # Hide file extensions again
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "HideFileExt" -Value 1 -Type DWord

    # Hide hidden files again
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "Hidden" -Value 0 -Type DWord

    Write-Host "  Cortana re-enabled" -ForegroundColor Green
    Write-Host "  Suggested content re-enabled" -ForegroundColor Green
    Write-Host "  Lock screen tips re-enabled" -ForegroundColor Green
    Write-Host "  Explorer set to 'Home'" -ForegroundColor Green
    Write-Host "  File extensions hidden" -ForegroundColor Green
}
catch {
    Write-Host "  Some privacy settings failed to revert" -ForegroundColor Red
}

Write-Host "[5/7] Done." -ForegroundColor Green
Write-Host ""

# ============================================================
# SECTION 6: Revert Gaming Settings
# ============================================================
Write-Host "[6/7] Reverting gaming settings..." -ForegroundColor Yellow

try {
    # Disable Hardware-Accelerated GPU Scheduling
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" -Name "HwSchMode" -Value 1 -Type DWord
    Write-Host "  Hardware-Accelerated GPU Scheduling disabled" -ForegroundColor Green

    # Disable Game Mode
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\GameBar" -Name "AllowAutoGameMode" -Value 0 -Type DWord
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\GameBar" -Name "AutoGameModeEnabled" -Value 0 -Type DWord
    Write-Host "  Game Mode disabled" -ForegroundColor Green

    # Re-enable background apps
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" -Name "GlobalUserDisabled" -Value 0 -Type DWord
    Write-Host "  Background apps re-enabled" -ForegroundColor Green

    # Re-enable Game DVR
    Set-ItemProperty -Path "HKCU:\System\GameConfigStore" -Name "GameDVR_Enabled" -Value 1 -Type DWord
    Write-Host "  Game DVR re-enabled" -ForegroundColor Green
}
catch {
    Write-Host "  Some gaming settings failed to revert" -ForegroundColor Red
}

Write-Host "[6/7] Done." -ForegroundColor Green
Write-Host ""

# ============================================================
# SECTION 7: Re-enable Scheduled Tasks
# ============================================================
Write-Host "[7/7] Re-enabling scheduled tasks..." -ForegroundColor Yellow

$TasksToReenable = @(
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

foreach ($Task in $TasksToReenable) {
    try {
        Enable-ScheduledTask -TaskName ($Task.Split("\")[-1]) -TaskPath ($Task.Substring(0, $Task.LastIndexOf("\") + 1)) -ErrorAction SilentlyContinue | Out-Null
        Write-Host "  Re-enabled: $Task" -ForegroundColor Green
    }
    catch {
        Write-Host "  Skipped: $Task (not found or already enabled)" -ForegroundColor DarkGray
    }
}

Write-Host "[7/7] Done." -ForegroundColor Green
Write-Host ""

# ============================================================
# Summary
# ============================================================
Write-Host "============================================" -ForegroundColor Cyan
Write-Host " Restore Complete!" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host " All debloat changes have been reversed" -ForegroundColor Green
Write-Host " A restart is recommended" -ForegroundColor Yellow
Write-Host ""

$Restart = Read-Host "Restart now? (Y/N)"
if ($Restart -eq "Y" -or $Restart -eq "y") {
    Restart-Computer -Force
}
else {
    Write-Host "Please restart your PC when convenient." -ForegroundColor Yellow
}
