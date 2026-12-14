<#
.SYNOPSIS
    Checks that this Windows machine is ready for the Herdr mobile app to connect.

.DESCRIPTION
    Read-only. Changes nothing. Prints PASS, WARN or FAIL for each requirement, then the
    values to type into the Herdr app. Exits with 1 if anything failed, so it can be used
    in automation.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\Test-HerdrRemoteAccess.ps1
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Continue'
$script:failed = 0

function Write-Check {
    param(
        [ValidateSet('PASS', 'WARN', 'FAIL')][string]$Status,
        [string]$Name,
        [string]$Detail
    )
    $colour = @{ PASS = 'Green'; WARN = 'Yellow'; FAIL = 'Red' }[$Status]
    Write-Host ("[{0}] {1}" -f $Status, $Name) -ForegroundColor $colour
    if ($Detail) { Write-Host ("       {0}" -f $Detail) }
    if ($Status -eq 'FAIL') { $script:failed++ }
}

# 1. Service
$service = Get-Service -Name sshd -ErrorAction SilentlyContinue
if (-not $service) {
    Write-Check FAIL 'OpenSSH Server installed' 'Add OpenSSH Server as an administrator, then run this check again.'
} else {
    Write-Check PASS 'OpenSSH Server installed'
    if ($service.Status -eq 'Running') {
        Write-Check PASS 'sshd running'
    } else {
        Write-Check FAIL 'sshd running' 'Run: Start-Service sshd'
    }
    if ($service.StartType -eq 'Automatic') {
        Write-Check PASS 'sshd starts with Windows'
    } else {
        Write-Check WARN 'sshd starts with Windows' 'Run: Set-Service sshd -StartupType Automatic'
    }
}

# 2. Port
$listening = Get-NetTCPConnection -LocalPort 22 -State Listen -ErrorAction SilentlyContinue
if ($listening) {
    Write-Check PASS 'Listening on port 22'
} else {
    Write-Check FAIL 'Listening on port 22' 'sshd is not accepting connections.'
}

# 3. Firewall
$rule = Get-NetFirewallRule -Name 'OpenSSH-Server-In-TCP' -ErrorAction SilentlyContinue
if (-not $rule) {
    Write-Check FAIL 'Firewall rule for SSH' 'Add OpenSSH Server as an administrator, then run this check again.'
} elseif ($rule.Enabled -ne 'True') {
    Write-Check FAIL 'Firewall rule for SSH' 'The rule exists but is disabled.'
} else {
    $remote = ($rule | Get-NetFirewallAddressFilter).RemoteAddress -join ', '
    Write-Check PASS 'Firewall rule for SSH' "Allowed from: $remote"
}

# 4. Tailscale
$tailscale = Get-Command tailscale.exe -ErrorAction SilentlyContinue
$tailscalePath = if ($tailscale) { $tailscale.Source } else { Join-Path $env:ProgramFiles 'Tailscale\tailscale.exe' }
$address = $null
if (-not (Test-Path -LiteralPath $tailscalePath)) {
    Write-Check FAIL 'Tailscale installed' 'Install Tailscale and sign in.'
} else {
    Write-Check PASS 'Tailscale installed'
    $ips = @(& $tailscalePath ip -4 2>$null)
    if ($LASTEXITCODE -eq 0 -and $ips.Count -gt 0 -and $ips[0]) {
        $address = ([string]$ips[0]).Trim()
        try {
            $status = & $tailscalePath status --json 2>$null | ConvertFrom-Json
            if ($status.Self.DNSName) { $address = $status.Self.DNSName.TrimEnd('.') }
        } catch { }
        Write-Check PASS 'Tailscale connected' "This machine: $address"
    } else {
        Write-Check FAIL 'Tailscale connected' 'Open Tailscale and sign in.'
    }
}

# 5. Keys
# True when the account belongs to Administrators, whether or not this terminal is elevated.
# whoami lists the group by SID even when it is held back by UAC, and SIDs do not vary by language.
$inAdmins  = [bool](@(whoami /groups /fo csv) -match 'S-1-5-32-544')
$userFile  = Join-Path $env:USERPROFILE '.ssh\authorized_keys'
$adminFile = Join-Path $env:ProgramData 'ssh\administrators_authorized_keys'

function Get-KeyCount {
    param([string]$Path)
    try {
        if (-not (Test-Path -LiteralPath $Path -ErrorAction Stop)) { return 0 }
        return @(Get-Content -LiteralPath $Path -ErrorAction Stop |
            Where-Object { $_ -match '^(ssh-|ecdsa-)' }).Count
    } catch {
        return -1
    }
}

if ($inAdmins) {
    $count = Get-KeyCount $adminFile
    if ($count -gt 0) {
        Write-Check PASS 'Key authorised (administrator account)' "$count key(s) in $adminFile"
    } elseif ($count -lt 0) {
        Write-Check WARN 'Key authorised (administrator account)' "Cannot read $adminFile from this terminal. Re-run as administrator to check."
    } else {
        Write-Check FAIL 'Key authorised (administrator account)' 'Add the phone key to the administrators file as an administrator. The per-user file is ignored for this account.'
    }
} else {
    $count = Get-KeyCount $userFile
    if ($count -gt 0) {
        Write-Check PASS 'Key authorised' "$count key(s) in $userFile"
    } else {
        Write-Check FAIL 'Key authorised' 'Add the phone public key to the authorized_keys file in your .ssh folder.'
    }
}

# Summary
$who = whoami
Write-Host ''
Write-Host 'Enter these in the Herdr app:'
Write-Host ("  Address: {0}" -f $(if ($address) { $address } else { '<laptop Tailscale name or 100.x address>' }))
Write-Host ("  User   : {0}   (if refused, try {1})" -f ($who -split '\\')[-1], $who)
Write-Host '  Port   : 22'
Write-Host ''

if ($script:failed -gt 0) {
    Write-Host ("{0} check(s) failed." -f $script:failed) -ForegroundColor Red
    exit 1
}
Write-Host 'All required checks passed.' -ForegroundColor Green
exit 0
