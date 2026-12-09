#Requires -Version 5.1
<#
.SYNOPSIS
Collects Windows desktop diagnostics and saves a timestamped CSV.
.PARAMETER OutputDirectory
Directory for generated CSV files. Defaults to reports beside this script.
.PARAMETER TestInternet
Resolves and tests HTTPS reachability to www.microsoft.com.
#>
[CmdletBinding()]
param(
    [string] $OutputDirectory = (Join-Path $PSScriptRoot 'reports'),
    [switch] $TestInternet
)

if ($env:OS -ne 'Windows_NT') {
    throw 'Run this script on Windows.'
}

function Invoke-DiagnosticCheck {
    param(
        [string] $Name,
        [scriptblock] $Action
    )

    try {
        $result = & $Action
        [pscustomobject]@{
            Check = $Name
            Status = $result.Status
            Details = $result.Details
        }
    }
    catch {
        [pscustomobject]@{
            Check = $Name
            Status = 'Error'
            Details = $_.Exception.Message
        }
    }
}

$results = @(
    Invoke-DiagnosticCheck 'Windows version' {
        $os = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
        @{ Status = 'Info'; Details = "$($os.Caption) | Version $($os.Version) | Build $($os.BuildNumber)" }
    }

    Invoke-DiagnosticCheck 'System drive space' {
        $drive = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$env:SystemDrive'" -ErrorAction Stop
        if (-not $drive -or $drive.Size -le 0) { throw 'System drive capacity unavailable.' }
        $percent = 100 * $drive.FreeSpace / $drive.Size
        $status = if ($percent -lt 10) { 'Review' } else { 'OK' }
        @{ Status = $status; Details = ('{0:N1} GB free ({1:N1}%)' -f ($drive.FreeSpace / 1GB), $percent) }
    }

    Invoke-DiagnosticCheck 'Active IPv4 adapters' {
        $adapters = @(Get-NetIPConfiguration -ErrorAction Stop | Where-Object {
            $_.NetAdapter.Status -eq 'Up' -and $_.IPv4Address
        })
        $routed = @($adapters | Where-Object { $_.IPv4DefaultGateway })
        $status = if ($routed.Count -gt 0) { 'OK' } else { 'Review' }
        @{ Status = $status; Details = "$($adapters.Count) active adapter(s) with IPv4. $($routed.Count) with an IPv4 default gateway." }
    }

    if ($TestInternet) {
        Invoke-DiagnosticCheck 'DNS resolution' {
            $null = Resolve-DnsName -Name 'www.microsoft.com' -Type A -DnsOnly -ErrorAction Stop
            @{ Status = 'OK'; Details = 'Resolved www.microsoft.com (IPv4).' }
        }

        Invoke-DiagnosticCheck 'TCP port 443 reachability' {
            $reachable = Test-NetConnection -ComputerName 'www.microsoft.com' -Port 443 -InformationLevel Quiet -WarningAction SilentlyContinue -ErrorAction Stop
            $status = if ($reachable) { 'OK' } else { 'Review' }
            @{ Status = $status; Details = "TCP connection to www.microsoft.com on port 443 succeeded: $reachable" }
        }
    }
)

$directory = New-Item -Path $OutputDirectory -ItemType Directory -Force -ErrorAction Stop
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$report = Join-Path $directory.FullName "diagnostics-$stamp-$PID.csv"
$results | Export-Csv -LiteralPath $report -NoTypeInformation -NoClobber -Encoding UTF8 -ErrorAction Stop
$results | Format-Table -AutoSize
Write-Host "Report saved to $report"
