
$ErrorActionPreference = "Stop"

$GitHubUser = "YOUR-USERNAME"
$Repo = "GPO-Route1"

$URL = "https://raw.githubusercontent.com/$GitHubUser/$Repo/main/wallpaper.jpg"

$Folder = "C:\GPO-Lab"
$Wallpaper = "$Folder\wallpaper.jpg"

New-Item -Path $Folder -ItemType Directory -Force | Out-Null

# Download corporate wallpaper
Invoke-WebRequest -Uri $URL -OutFile $Wallpaper -UseBasicParsing

# Apply wallpaper
Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name Wallpaper -Value $Wallpaper

if (-not ("LabWallpaper" -as [type])) {
    Add-Type @"
using System.Runtime.InteropServices;
public class LabWallpaper {
    [DllImport("user32.dll", CharSet=CharSet.Unicode)]
    public static extern bool SystemParametersInfo(
        int action, int param, string path, int flags);
}
"@
}

[LabWallpaper]::SystemParametersInfo(20, 0, $Wallpaper, 3)

# Create local user
if (-not (Get-LocalUser -Name "LabAdmin" -ErrorAction SilentlyContinue)) {
    $Password = Read-Host "Enter LabAdmin password" -AsSecureString

    New-LocalUser -Name "LabAdmin" -Password $Password -Description "Corporate Lab Account"

    Add-LocalGroupMember -Group "Users" -Member "LabAdmin"
}

# Enforce local account policies
net accounts /minpwlen:12 /maxpwage:90 /lockoutthreshold:5 /lockoutduration:15 /lockoutwindow:15

# Execution log
Add-Content "$Folder\PolicyLog.txt" "$(Get-Date) - Policy executed"

Write-Host "Policy applied successfully!" -ForegroundColor Green
