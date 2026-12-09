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

## Troubleshooting example · Wi-Fi is connected but a site will not load

1. Run `Get-NetIPConfiguration` and check that the Wi-Fi adapter has an IP address and a default gateway.
2. Run `Resolve-DnsName example.com` to see whether the hostname resolves. Use the affected service’s approved hostname for a real ticket.
3. Run `.\Get-SupportDiagnostics.ps1 -Target example.com -Port 443` and check `TcpTestSucceeded`.
4. If DNS resolves and TCP succeeds, check whether the problem is specific to the affected site, browser, or proxy. If TCP fails, test another approved endpoint to narrow the scope.
