# PC Health Check

A PowerShell script that runs basic checks on a Windows PC and adds the results to a dated log. I built it to learn PowerShell.

## What it checks
- **System:** Windows version, usable RAM and uptime
- **Disks:** warns if a drive has less than 15% free
- **Network:** tests the connection and DNS separately
- **Printers:** checks the Print Spooler, then each printer's status

## How to run it
```powershell
Set-ExecutionPolicy -Scope Process RemoteSigned
.\PC-HealthCheck.ps1
```

## Example output
```
== DISKS ==
[WARNING] C: 7.1% free
== NETWORK ==
[OK] Internet reachable
[OK] DNS working
```

## Possible improvements
- Warn when the PC hasn't been restarted for over 7 days
- Run automatically with Task Scheduler