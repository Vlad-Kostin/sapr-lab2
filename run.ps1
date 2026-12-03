param(
    [Parameter(Mandatory)] [ValidateRange(1, 999)] [int]$Number,
    [Parameter(Mandatory)] [string]$Date,
    [Parameter(Mandatory)] [ValidatePattern('^[A-Za-z]{4}$')] [string]$Surname,
    [Parameter(Mandatory)] [ValidatePattern('^[A-Za-z]{4}$')] [string]$GivenName,
    [string]$ModelSim
)
$ErrorActionPreference = 'Stop'
$culture = [Globalization.CultureInfo]::InvariantCulture
$parsedDate = [DateTime]::ParseExact($Date, 'dd.MM.yyyy', $culture)
if (!$ModelSim) {
    $installed = Get-Command vsim.exe -ErrorAction SilentlyContinue
    $ModelSim = if ($installed) { $installed.Source } else { 'C:\altera\13.0\modelsim_ase\win32aloem\vsim.exe' }
}
$ModelSim = (Get-Command $ModelSim).Source

function ConvertTo-AsciiHex([string]$Text) {
    -join ([Text.Encoding]::ASCII.GetBytes($Text.ToUpperInvariant()) | ForEach-Object { $_.ToString('X2') })
}

$values = @(
    ('`define PROFILE_NUMBER 32''h{0:X8}' -f $Number),
    ('`define PROFILE_DATE 32''h{0}' -f $parsedDate.ToString('ddMMyyyy', $culture)),
    ('`define PROFILE_SURNAME 32''h{0}' -f (ConvertTo-AsciiHex $Surname)),
    ('`define PROFILE_GIVEN_NAME 32''h{0}' -f (ConvertTo-AsciiHex $GivenName))
)
$values | Set-Content -LiteralPath (Join-Path $PSScriptRoot 'tb\profile.svh') -Encoding Ascii

Push-Location $PSScriptRoot
try {
    & $ModelSim -c -do 'do scripts/run.do' | Tee-Object -FilePath 'modelsim.log'
    if ($LASTEXITCODE -ne 0) { throw "ModelSim завершился с кодом $LASTEXITCODE." }
    foreach ($mode in 1, 0) {
        if (!(Select-String -LiteralPath 'modelsim.log' -SimpleMatch "PASS: lab2 DEMO_MODE=$mode")) {
            throw "Режим $mode не дошёл до конца теста. См. modelsim.log."
        }
    }
    if (!(Select-String -LiteralPath 'modelsim.log' -SimpleMatch 'PASS: lab2 patterns')) {
        throw 'Проверка всех разрядов не дошла до конца. См. modelsim.log.'
    }
} finally {
    Pop-Location
}
