# Windows IT Support Toolkit

Run `.\Get-SupportDiagnostics.ps1` from PowerShell on Windows to check OS details, available disk space, and TCP connectivity. Pass `-Target example.com -Port 443` to choose an approved endpoint and port. By default the script checks only the local machine. The script does not change system settings. Review output before sharing it, since it may show machine or network details.
 
## Run the checks

From the repository directory on Windows, run:

```powershell
.\Get-SupportDiagnostics.ps1
.\Get-SupportDiagnostics.ps1 -Target example.com -Port 443
```

### Example output

The values below are illustrative.

```text
Caption        : Microsoft Windows 11 Pro
Version        : 10.0.26100
LastBootUpTime : 12/3/2026 9:00:00 AM

DeviceID FreeGiB
-------- -------
C:        124.67

ComputerName     : example.com
RemotePort       : 443
TcpTestSucceeded : True
```

A failed TCP check tells you that the selected endpoint and port could not be reached from this machine. Verify that you chose the intended port and that the destination service is listening before investigating the network.
