# Compare two offline CSV exports. No connection to a directory service is required.
[CmdletBinding()]
param(
    [string] $DirectoryFile = (Join-Path $PSScriptRoot 'directory.csv'),
    [string] $InventoryFile = (Join-Path $PSScriptRoot 'inventory.csv')
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Get-ComputerCounts {
    param([string] $Path)
    $counts = @{}
    foreach ($row in (Import-Csv -LiteralPath $Path)) {
        if (-not $row.PSObject.Properties['ComputerName'] -or
            [string]::IsNullOrWhiteSpace($row.ComputerName)) {
            throw 'Every row must include a nonblank ComputerName.'
        }
        $key = $row.ComputerName.Trim().ToUpperInvariant()
        $counts[$key] = 1 + [int]$counts[$key]
    }
    if ($counts.Count -eq 0) { throw 'No computer records found.' }
    return $counts
}

$directory = Get-ComputerCounts $DirectoryFile
$inventory = Get-ComputerCounts $InventoryFile
$names = @($directory.Keys) + @($inventory.Keys) | Sort-Object -Unique
foreach ($name in $names) {
    $left = [int]$directory[$name]
    $right = [int]$inventory[$name]
    $status = if ($left -gt 1 -or $right -gt 1) { 'Duplicate' }
              elseif ($left -eq 0) { 'Inventory only' }
              elseif ($right -eq 0) { 'Directory only' }
              else { 'Both lists' }
    [pscustomobject]@{
        ComputerName = $name
        DirectoryRows = $left
        InventoryRows = $right
        Status = $status
    }
}
