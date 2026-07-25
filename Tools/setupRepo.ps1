# Abort on first error
$PSNativeCommandUseErrorActionPreference = $true
$ErrorActionPreference = "Stop"

# If not loaded already pull in the shared config
if (!$Global:SharedConfigurationLoaded) {
  Write-Host -ForegroundColor Green "Importing Shared Configuration"
  . "$PSScriptRoot\sharedConfig.ps1"
}

If (![System.IO.File]::Exists(".env")) {
  Write-Host -ForegroundColor Red "ERROR: .env file must be created and configured to run this."
  Exit
}

$stagingRootPath="./Staging"

if ([System.IO.Directory]::Exists("$stagingRootPath")) {
  if (![string]::IsNullOrEmpty((Get-Item -Path "$stagingRootPath").LinkType)) {
    Write-Host -ForegroundColor Red "ERROR: $stagingRootPath must be a normal directory, not a link. Please remove the old link and rerun this script."
    Exit
  }
}
else {
  New-Item -ItemType "Directory" -Path "$stagingRootPath" | Out-Null
}

foreach ($variant in $Global:Variants) {
  Write-Host -ForegroundColor Cyan "Setting variant $($variant.VariantName) using $($variant.StagingFolderPath) and linked to $($variant.PluginModulePath)"

  if ([System.IO.Directory]::Exists("$($variant.StagingFolderPath)")) {
    if ((Get-Item -Path "$($variant.StagingFolderPath)").LinkType -eq "Junction") {
      Continue
    }

    Write-Host -ForegroundColor Red "ERROR: $($variant.StagingFolderPath) must be missing or a Junction. Please move or delete the existing directory and rerun this script."
    Exit
  }

  New-Item -ItemType Junction -Path "$($variant.StagingFolderPath)" -Value "$($variant.PluginModulePath)"

  if ([System.IO.Directory]::Exists("$($variant.StagingFolderPath)")) {
    if ((Get-Item -Path "$($variant.StagingFolderPath)").LinkType -ne "Junction") {
      Write-Host -ForegroundColor Red "ERROR: Folder junction creation failed."
      Exit
    }
  }
}

Write-Host -ForegroundColor Cyan "`n`n"
Write-Host -ForegroundColor Cyan "**************************************************"
Write-Host -ForegroundColor Cyan "**          Folder Junctions Created            **"
Write-Host -ForegroundColor Cyan "**************************************************"
Write-Host -ForegroundColor Cyan "`n`n"
