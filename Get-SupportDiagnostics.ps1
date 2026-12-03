[CmdletBinding()]
param(
    [string]$Target = 'localhost',

    [ValidateRange(1, 65535)]
    [int]$Port = 443
)

Get-CimInstance -ClassName Win32_OperatingSystem |
    Select-Object Caption, Version, LastBootUpTime |
    Format-List

Get-CimInstance -ClassName Win32_LogicalDisk -Filter 'DriveType = 3' |
    Select-Object DeviceID, @{Name='FreeGiB'; Expression={[math]::Round($_.FreeSpace / 1GB, 2)}} |
    Format-Table -AutoSize

Test-NetConnection -ComputerName $Target -Port $Port |
    Select-Object ComputerName, RemotePort, TcpTestSucceeded |
    Format-List
