$ErrorActionPreference = 'Stop'
$scriptPath = Join-Path $PSScriptRoot 'Compare-Inventory.ps1'
$results = @(& $scriptPath)
$expected = @(
    'LAB-01,1,1,Both lists'
    'LAB-02,1,0,Directory only'
    'LAB-03,0,1,Inventory only'
    'LAB-04,2,1,Duplicate'
)
$actual = foreach ($row in $results) {
    $row.ComputerName, $row.DirectoryRows, $row.InventoryRows, $row.Status -join ','
}
if (($actual -join '|') -cne ($expected -join '|')) {
    throw "Unexpected inventory result: $actual"
}
$reverse = @(& $scriptPath -DirectoryFile (Join-Path $PSScriptRoot 'inventory.csv') -InventoryFile (Join-Path $PSScriptRoot 'directory.csv'))
if ($reverse[1].Status -ne 'Inventory only' -or $reverse[3].InventoryRows -ne 2 -or $reverse[3].Status -ne 'Duplicate') {
    throw 'The reversed inputs were classified incorrectly.'
}
'Passed all four classifications and the reversed input check.'

# A missing export or blank name must never look like a successful comparison.
$fixture = New-TemporaryFile
try {
    $cases = @(
        @{ Rows = @('ComputerName'); Message = 'No computer records found.' }
        @{ Rows = @('Device','LAB-01'); Message = 'Every row must include a nonblank ComputerName.' }
        @{ Rows = @('ComputerName','"    "'); Message = 'Every row must include a nonblank ComputerName.' }
    )
    foreach ($case in $cases) {
        Set-Content -LiteralPath $fixture.FullName -Value $case.Rows
        $failure = $null
        try { $null = & $scriptPath -DirectoryFile $fixture.FullName }
        catch { $failure = $_.Exception.Message }
        if ($failure -ne $case.Message) { throw "Expected rejection for invalid input. Received: $failure" }
    }
    Set-Content -LiteralPath $fixture.FullName -Value @('ComputerName','lab-01',' LAB-01 ','LAB-01')
    $repeats = @(& $scriptPath -DirectoryFile $fixture.FullName)
    if ($repeats[0].DirectoryRows -ne 3 -or $repeats[0].Status -ne 'Duplicate') {
        throw 'Repeated names must be normalized and counted.'
    }
    'Passed empty export, missing column, blank name and repeated-name checks.'
} finally {
    Remove-Item -LiteralPath $fixture.FullName
}
