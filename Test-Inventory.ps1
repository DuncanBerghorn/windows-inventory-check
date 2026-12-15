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
