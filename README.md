# Windows IT Support Toolkit

Run `.\Get-SupportDiagnostics.ps1` from PowerShell on Windows to check OS details, available disk space, and TCP connectivity. Pass `-Target example.com -Port 443` to choose an approved endpoint and port. By default the script checks only the local machine. The script does not change system settings. Review output before sharing it, since it may show machine or network details.
