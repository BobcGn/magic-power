# Read-only inventory. No raw paths, names, or serial numbers are printed.
$ErrorActionPreference = 'Stop'
if ($env:OS -ne 'Windows_NT') { throw 'Requires Windows.' }

$os = Get-CimInstance -ClassName Win32_OperatingSystem
$admin = [Security.Principal.WindowsBuiltInRole]::Administrator
$principal = [Security.Principal.WindowsPrincipal]::new([Security.Principal.WindowsIdentity]::GetCurrent())
Write-Output ("OS={0} Build={1} Arch={2} Elevated={3}" -f $os.Caption, $os.BuildNumber, $os.OSArchitecture, $principal.IsInRole($admin))
foreach ($tool in @('git', 'rustc', 'cargo')) {
    if (Get-Command $tool -CommandType Application -ErrorAction SilentlyContinue) {
        & $tool --version
    } else {
        Write-Output "$tool unavailable"
    }
}

# Only candidate PnP nodes, not proof of a raw HID interface or a clean driver stack.
$pattern = '(?i)VID[&_](?:0001|0002)?(?:004C|05AC)[&_]PID[&_](0269|0323|030D|0310)(?:[&\\]|$)'
$nodes = @(Get-PnpDevice -PresentOnly | Where-Object {
    $_.InstanceId -match '^(HID|BTHENUM)\\' -and $_.InstanceId -match $pattern
})
if ($nodes.Count -eq 0) {
    Write-Output 'No matching PnP node. Check pairing and hardware IDs locally. Result inconclusive.'
}
foreach ($node in $nodes) {
    $product = [regex]::Match($node.InstanceId, $pattern).Groups[1].Value
    Write-Output ("Candidate PID={0} Class={1} Status={2}" -f $product, $node.Class, $node.Status)
    foreach ($key in @('DriverProvider', 'DriverVersion', 'Service', 'UpperFilters', 'LowerFilters')) {
        try {
            $prop = Get-PnpDeviceProperty -InstanceId $node.InstanceId -KeyName "DEVPKEY_Device_$key" -ErrorAction Stop
            $value = $prop.Data -join ','
            if (-not $value) { $value = 'not reported' }
        } catch {
            $value = 'unavailable'
        }
        Write-Output ("  {0}={1}" -f $key, $value)
    }
}
Write-Output 'Inventory only. Verify the parent and class filters locally before interpreting captures.'
