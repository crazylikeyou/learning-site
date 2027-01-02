$ErrorActionPreference = 'Stop'
$env:TEXMFHOME = 'E:\G\codex\texmf'

$sourceDir = $PSScriptRoot
$buildDir = Join-Path $sourceDir 'build'
New-Item -ItemType Directory -Force -Path $buildDir | Out-Null
$engine = 'E:\G\codex\TinyTeX\TinyTeX\bin\windows\xelatex.exe'
$pdfToPpm = 'C:\Users\qingyu\.cache\codex-runtimes\codex-primary-runtime\dependencies\native\poppler\Library\bin\pdftoppm.exe'

$diagrams = @(
  'a1a-inverting','a1b-noninverting','a1c-summing','a2-diode-charger','a3-mosfet-cs',
  'a4-bjt-ce-re','a5-feedback-mosfet','a6-wien-bridge',
  'b1-noninverting-sum','b2-diode-ramp','b3-bjt-ce-divider','b4-source-follower',
  'b5-positive-feedback','b6-active-lowpass'
)

foreach ($name in $diagrams) {
  $tex = Join-Path $sourceDir "$name.tex"
  $compileLog = Join-Path $buildDir "$name.compile.log"
  & $engine '-interaction=nonstopmode' '-halt-on-error' "-output-directory=$buildDir" $tex *> $compileLog
  if ($LASTEXITCODE -ne 0) {
    Write-Output "FAILED: $name"
    Get-Content -LiteralPath $compileLog -Tail 18
    continue
  }
  $pdf = Join-Path $buildDir "$name.pdf"
  $png = Join-Path $sourceDir $name
  & $pdfToPpm -png -r 260 -singlefile $pdf $png
  if ($LASTEXITCODE -ne 0) { throw "pdftoppm failed for $name.pdf" }
  Write-Output "OK: $name"
}
