<#
.SYNOPSIS
    Install Rootiest Iosevka from the latest GitHub release.

.DESCRIPTION
    Installs for the current user by default (no administrator needed).

    .\windows.ps1              all TTF styles plus the Nerd Font variants
    .\windows.ps1 -Minimal     Regular, Bold, Italic and Oblique (plain + Nerd Font)
    .\windows.ps1 -Ttc         all styles as TTC collections (smaller on disk)
    .\windows.ps1 -AllUsers    install for every user (run as administrator)
    .\windows.ps1 -Uninstall   remove the fonts this script installed
#>
param (
    [switch]$Minimal,
    [switch]$Ttc,
    [switch]$AllUsers,
    [switch]$Uninstall
)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

$Repo = "rootiest/rootiest-iosevka"
$Url = "https://github.com/$Repo/releases/latest/download"
$Plan = "IosevkaRootiestV2"

if ($AllUsers) {
    $FontDir = Join-Path $env:WINDIR "Fonts"
    $RegPath = "HKLM:\Software\Microsoft\Windows NT\CurrentVersion\Fonts"
} else {
    $FontDir = Join-Path $env:LOCALAPPDATA "Microsoft\Windows\Fonts"
    $RegPath = "HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts"
}
New-Item -ItemType Directory -Force -Path $FontDir | Out-Null
if (-not (Test-Path $RegPath)) { New-Item -Path $RegPath -Force | Out-Null }

if ($Uninstall) {
    Get-ItemProperty -Path $RegPath | ForEach-Object {
        $_.PSObject.Properties | Where-Object { $_.Name -like "Iosevka*Rootiest*" -or $_.Name -like "$Plan*" } |
            ForEach-Object { Remove-ItemProperty -Path $RegPath -Name $_.Name }
    }
    Get-ChildItem -Path $FontDir -Filter "$Plan*" | Remove-Item -Force -ErrorAction Continue
    Write-Host "Removed Rootiest Iosevka (fonts in use are removed after sign-out)."
    exit
}

$Temp = Join-Path ([System.IO.Path]::GetTempPath()) "rootiest-iosevka-$(Get-Random)"
New-Item -ItemType Directory -Path $Temp | Out-Null

function Get-Package([string]$Name) {
    Write-Host "Downloading $Name"
    $xz = Join-Path $Temp "$Name.tar.xz"
    Invoke-WebRequest -Uri "$Url/RootiestIosevka-$Name.tar.xz" -OutFile $xz
    # Through cmd, so a tar error on stderr does not stop the script
    cmd /c "tar -xJf `"$xz`" -C `"$Temp`" 2>nul"
    if ($LASTEXITCODE -ne 0) {
        # This tar has no xz support, use the zip copy
        $zip = Join-Path $Temp "$Name.zip"
        Invoke-WebRequest -Uri "$Url/RootiestIosevka-$Name.zip" -OutFile $zip
        Expand-Archive -Path $zip -DestinationPath $Temp -Force
    }
}

if ($Minimal) {
    $files = "$Plan-Regular.ttf", "$Plan-Bold.ttf", "$Plan-Italic.ttf", "$Plan-Oblique.ttf",
        "${Plan}NerdFont-Regular.ttf", "${Plan}NerdFont-Bold.ttf",
        "${Plan}NerdFont-Italic.ttf", "${Plan}NerdFont-Oblique.ttf"
    foreach ($file in $files) {
        Write-Host "Downloading $file"
        Invoke-WebRequest -Uri "$Url/$file" -OutFile (Join-Path $Temp $file)
    }
} elseif ($Ttc) {
    Get-Package "TTC"
    Get-Package "NerdFont-TTC"
} else {
    Get-Package "TTF"
    Get-Package "NerdFont"
}

Get-ChildItem -Path $Temp -Recurse -Include "*.ttf", "*.ttc" | ForEach-Object {
    Write-Host "Installing $($_.Name)"
    $target = Join-Path $FontDir $_.Name
    Copy-Item $_.FullName $target -Force
    $value = if ($AllUsers) { $_.Name } else { $target }
    New-ItemProperty -Path $RegPath -Name "$($_.BaseName) (TrueType)" `
        -PropertyType String -Value $value -Force | Out-Null
}

Remove-Item -Recurse -Force $Temp
Write-Host "Done. Restart open apps to see the new fonts."
