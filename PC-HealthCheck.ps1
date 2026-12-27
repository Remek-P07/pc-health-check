function Get-SystemSection {
    $os = Get-CimInstance Win32_OperatingSystem
    $uptime = (Get-Date) - $os.LastBootUpTime
    $ramGB = [math]::Round($os.TotalVisibleMemorySize / 1MB, 1)

    "== SYSTEM =="
    "PC name: $env:COMPUTERNAME"
    "Windows: $($os.Caption)"
    "RAM: $ramGB GB"
    "Uptime: $($uptime.Days) days, $($uptime.Hours) hours"
}
function Get-DiskSection {
    "== DISKS =="
    $disks = Get-Volume | Where-Object { $_.DriveLetter -and $_.DriveType -eq 'Fixed' -and $_.Size -gt 0 }

    foreach ($disk in $disks) {
        $percentFree = [math]::Round($disk.SizeRemaining / $disk.Size * 100, 1)
        $status = if ($percentFree -lt 15) { "WARNING" } else { "OK" }
        "[$status] $($disk.DriveLetter): $percentFree% free"
    }
}
function Get-NetworkSection {
    "== NETWORK =="
    if (Test-Connection 8.8.8.8 -Count 2 -Quiet) { "[OK] Internet reachable" }
    else { "[WARNING] No reply from 8.8.8.8" }

    try {
        Resolve-DnsName "www.york.ac.uk" -ErrorAction Stop | Out-Null
        "[OK] DNS working"
    }
    catch { "[WARNING] DNS lookup failed" }
}

function Get-PrinterSection {
    "== PRINTERS =="
    $spooler = Get-Service Spooler
    if ($spooler.Status -ne 'Running') {
        "[WARNING] Print Spooler is $($spooler.Status)"
        return
    }

    foreach ($printer in Get-Printer) {
        $status = if ($printer.PrinterStatus -eq 'Normal') { "OK" } else { "WARNING" }
        "[$status] $($printer.Name): $($printer.PrinterStatus)"
    }
}

$report = @(
    "PC HEALTH CHECK - $(Get-Date -Format 'dd/MM/yyyy HH:mm')"
    Get-SystemSection
    Get-DiskSection
    Get-NetworkSection
    Get-PrinterSection
    "----------------------------------------"
    ""
)

$path = Join-Path $PSScriptRoot "HealthLog.txt"
$report | Add-Content $path
$report
"Saved to $path"