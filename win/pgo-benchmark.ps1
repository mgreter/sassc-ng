[CmdletBinding()]
param(
  [ValidateSet('x64', 'Win32')]
  [string]$Platform = 'x64',
  [ValidateRange(1, 100)]
  [int]$Runs = 1,
  [string]$MSBuild = 'msbuild.exe',
  [string]$Node = 'node.exe'
)

$ErrorActionPreference = 'Stop'
$project = Join-Path $PSScriptRoot 'sassc.vcxproj'
$sasscRoot = Split-Path $PSScriptRoot -Parent
$bench = Join-Path (Split-Path $sasscRoot -Parent) 'bench'
$runner = Join-Path $bench 'run.js'
if (-not (Test-Path -LiteralPath (Join-Path $bench 'node_modules') -PathType Container)) {
  throw "Benchmark dependencies are missing. Run npm ci --ignore-scripts in $bench first."
}
$msbuildCommand = Get-Command $MSBuild -CommandType Application -ErrorAction Stop | Select-Object -First 1
$nodeCommand = Get-Command $Node -CommandType Application -ErrorAction Stop | Select-Object -First 1
$runRoot = Join-Path $sasscRoot (Join-Path 'bin\pgo' "$Platform-$([guid]::NewGuid().ToString('N'))")
$outDir = Join-Path $runRoot 'bin'
$trainingDir = Join-Path $runRoot 'training'
$optimizeDir = Join-Path $runRoot 'optimize'
New-Item -ItemType Directory -Path $outDir, $trainingDir, $optimizeDir -ErrorAction Stop | Out-Null

function Build-Phase([string]$configuration, [string]$intermediate) {
  $log = Join-Path $runRoot "$configuration.log"
  $args = @($project, '/t:Build', "/p:Configuration=$configuration", "/p:Platform=$Platform",
    "/p:OutDir=$outDir\\", "/p:IntDir=$intermediate\\", '/m', '/v:normal', '/nologo')
  & $msbuildCommand.Source @args 2>&1 | Tee-Object -FilePath $log
  $code = $LASTEXITCODE
  if ($code -ne 0) { throw "MSBuild $configuration failed with exit code $code; see $log" }
  if (Select-String -LiteralPath $log -Pattern 'warning (PG[0-9]+|C49[0-9]+):') {
    throw "MSBuild reported a profile-guided optimization warning; see $log"
  }
}

Push-Location $sasscRoot
try {
  Write-Host "PGO artifacts: $runRoot"
  Build-Phase 'Training' $trainingDir
  $exe = Join-Path $outDir 'sassc.exe'
  $pgd = Join-Path $outDir 'sassc.pgd'
  if (-not (Test-Path -LiteralPath $exe -PathType Leaf) -or
      -not (Test-Path -LiteralPath $pgd -PathType Leaf)) {
    throw 'Instrumented SassC or its profile database was not produced.'
  }
  & $nodeCommand.Source $runner --compiler sassc --sassc $exe --warmup 0 --runs $Runs
  if ($LASTEXITCODE -ne 0) { throw "Benchmark training failed with exit code $LASTEXITCODE." }
  $profiles = @(Get-ChildItem -LiteralPath $outDir -Filter 'sassc!*.pgc' -File | Where-Object { $_.Length -gt 0 })
  if (-not $profiles.Count) { throw 'Benchmark produced no nonempty PGO profile data.' }
  Build-Phase 'Optimize' $optimizeDir
  $log = Join-Path $runRoot 'Optimize.log'
  if (-not (Select-String -LiteralPath $log -Pattern '^\s*[1-9][0-9]* of [0-9]+ functions .*optimized using profile data')) {
    throw "The optimized link did not confirm profile use for any functions; see $log"
  }
  Write-Host "Profile-guided SassC: $exe"
}
finally {
  Pop-Location
}
