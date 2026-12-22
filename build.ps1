param(
    [string]$Godot = "$PSScriptRoot\.tools\Godot_v4.5.1-stable_win64_console.exe",
    [string]$Template = "$PSScriptRoot\.tools\windows_release_x86_64.exe"
)
$ErrorActionPreference = 'Stop'
$Godot = (Resolve-Path -LiteralPath $Godot).Path
$Template = (Resolve-Path -LiteralPath $Template).Path
foreach ($d in @('.tools','QA','Release')) {
    New-Item -ItemType Directory -Force -Path (Join-Path $PSScriptRoot $d) | Out-Null
}
$localTemplate = Join-Path $PSScriptRoot '.tools\windows_release_x86_64.exe'
if ($Template -ne $localTemplate) {
    Copy-Item -LiteralPath $Template -Destination $localTemplate
}
$game = Join-Path $PSScriptRoot 'Game'
function Invoke-FluxBuildStep([string]$Step,[string[]]$Arguments) {
    $log = Join-Path $PSScriptRoot "QA\$Step.log"
    & $Godot --headless --path $game --log-file $log @Arguments
    if ($LASTEXITCODE -ne 0 -or (Select-String -Path $log -Pattern 'SCRIPT ERROR:|^ERROR:' -Quiet)) {
        throw "Failed at $Step. See $log"
    }
}
Invoke-FluxBuildStep 'import' @('--import')
foreach ($test in @('basics','coverage','notices')) {
    Invoke-FluxBuildStep $test @('--script',"../QA/$test.gd")
}
Invoke-FluxBuildStep 'export' @('--export-release','Windows Desktop','../Release/Flux Core.exe')
Get-Item -LiteralPath (Join-Path $PSScriptRoot 'Release\Flux Core.exe')

