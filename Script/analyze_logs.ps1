
# Windows Security Log Investigation
# Script: analyze_logs.ps1

Write-Host "===================================="
Write-Host " WINDOWS SECURITY LOG ANALYSIS"
Write-Host "===================================="

# Create output folder
$OutputFolder = "$PSScriptRoot\Logs"

if (!(Test-Path $OutputFolder)) {
    New-Item -ItemType Directory -Path $OutputFolder | Out-Null
}

# Analyze successful logins (Event ID 4624)
Write-Host "`n[+] Collecting Successful Logins..."

Get-WinEvent -FilterHashtable @{
    LogName = 'Security'
    Id = 4624
} -MaxEvents 100 |
Select-Object TimeCreated, Id, Message |
Export-Csv "$OutputFolder\successful_logins.csv" -NoTypeInformation

# Analyze failed logins (Event ID 4625)
Write-Host "[+] Collecting Failed Logins..."

Get-WinEvent -FilterHashtable @{
    LogName = 'Security'
    Id = 4625
} -MaxEvents 100 |
Select-Object TimeCreated, Id, Message |
Export-Csv "$OutputFolder\failed_logins.csv" -NoTypeInformation

# Analyze special privilege assignments (Event ID 4672)
Write-Host "[+] Collecting Privileged Logins..."

Get-WinEvent -FilterHashtable @{
    LogName = 'Security'
    Id = 4672
} -MaxEvents 100 |
Select-Object TimeCreated, Id, Message |
Export-Csv "$OutputFolder\privileged_logins.csv" -NoTypeInformation

Write-Host "`n===================================="
Write-Host " LOG ANALYSIS COMPLETED"
Write-Host " Check the Logs folder for CSV files."
Write-Host "===================================="
