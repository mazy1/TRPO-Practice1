param([Parameter(Mandatory=$true)][string]$Fasm)
$ErrorActionPreference = 'Stop'
$compiler = (Resolve-Path -LiteralPath $Fasm).Path
$source = Join-Path $PSScriptRoot 'boot.asm'
$sector = Join-Path $PSScriptRoot 'boot-sector.bin'
$image = Join-Path $PSScriptRoot 'boot-v6.img'
& $compiler $source $sector
if ($LASTEXITCODE -ne 0) { throw "FASM failed with exit code $LASTEXITCODE" }
$bytes = [IO.File]::ReadAllBytes($sector)
if ($bytes.Length -ne 512 -or $bytes[510] -ne 0x55 -or $bytes[511] -ne 0xAA) {
    throw 'Expected a 512-byte sector with the 55 AA signature.'
}
$floppy = [byte[]]::new(1474560)
[Array]::Copy($bytes,$floppy,$bytes.Length)
[IO.File]::WriteAllBytes($image,$floppy)
Get-Item -LiteralPath $image | Select-Object Name,Length