# Build using PowerShell 7, NSIS 3.13 and the official Node.js 24.24.0 x64 ZIP.
param(
    [Parameter(Mandatory)][string]$NodeZip,
    [Parameter(Mandatory)][string]$MakeNSIS,
    [Parameter(Mandatory)][string]$OutDir
)
$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot -Parent
$version = (Get-Content -LiteralPath "$repo\package.json" -Raw | ConvertFrom-Json).version
if ($version -notmatch '^\d+\.\d+\.\d+$') { throw 'Invalid package version' }
if ((Get-FileHash -LiteralPath $NodeZip -Algorithm SHA256).Hash -ne '97cde0e6f2bfc44422cdb37ea507ca06f257b8bd70852ee532d44684e46561fc') {
    throw 'Expected the official node-v24.24.0-win-x64.zip'
}
$MakeNSIS = (Resolve-Path -LiteralPath $MakeNSIS).Path
if (Test-Path -LiteralPath $OutDir) { throw 'Use a new, empty build path' }
$out = (New-Item -ItemType Directory -Path $OutDir).FullName
$stage = "$out\payload"
$app = "$stage\app"
$runtime = "$stage\runtime"
New-Item -ItemType Directory -Path $app,$runtime | Out-Null
$archive = [IO.Compression.ZipFile]::OpenRead((Resolve-Path -LiteralPath $NodeZip).Path)
try {
    foreach ($item in 'node.exe','LICENSE') {
        $entry = $archive.GetEntry("node-v24.24.0-win-x64/$item")
        [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, "$runtime\$item")
    }
} finally { $archive.Dispose() }
$files = @('LICENSE','serve.mjs','render.mjs','codex.mjs','home.html','template.html','answer-spec.md','topic-spec.md','vibe-learning.ico')
$vendor = @(git -C $repo ls-files -- vendor)
if ($LASTEXITCODE -or $vendor.Count -lt 1) { throw 'Build from a Git checkout' }
foreach ($name in $files + $vendor) {
    if ($name -notmatch '^[\w./-]+$' -or $name.Contains('..')) { throw "Invalid path $name" }
    $target = Join-Path $app $name
    New-Item -ItemType Directory -Path (Split-Path $target -Parent) -Force | Out-Null
    Copy-Item -LiteralPath (Join-Path $repo $name) -Destination $target
}
foreach ($name in 'serve','render','codex') {
    & "$runtime\node.exe" --check "$app\$name.mjs"
    if ($LASTEXITCODE) { throw 'JavaScript syntax check failed' }
}
$csc = "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
& $csc /nologo /target:winexe /platform:x64 /optimize+ /codepage:65001 "/win32icon:$app\vibe-learning.ico" "/out:$stage\CodexVibeLearning.exe" /reference:System.Windows.Forms.dll "$PSScriptRoot\Launcher.cs"
if ($LASTEXITCODE) { throw 'Failed to compile launcher' }
$all = @(Get-ChildItem -LiteralPath $stage -File -Recurse)
$size = [Math]::Ceiling(($all | Measure-Object Length -Sum).Sum / 1024)
$remove = @(
    foreach ($file in $all) { 'Delete "$INSTDIR\' + [IO.Path]::GetRelativePath($stage,$file.FullName) + '"' }
    foreach ($dir in (Get-ChildItem -LiteralPath $stage -Recurse -Directory | Sort-Object FullName -Descending)) {
        'RMDir "$INSTDIR\' + [IO.Path]::GetRelativePath($stage,$dir.FullName) + '"'
    }
)
$remove | Set-Content -LiteralPath "$out\remove-files.nsh" -Encoding utf8BOM
& $MakeNSIS /V3 /INPUTCHARSET UTF8 "/DVERSION=$version" "/DPAYLOAD=$stage" "/DOUTDIR=$out" "/DSIZEKB=$size" "$PSScriptRoot\setup.nsi"
if ($LASTEXITCODE) { throw 'Failed to compile installer' }
$name = "Codex-Vibe-Learning-$version-Windows-x64-Setup.exe"
$sha = (Get-FileHash -LiteralPath "$out\$name" -Algorithm SHA256).Hash.ToLowerInvariant()
"$sha  $name" | Set-Content -LiteralPath "$out\SHA256SUMS.txt" -Encoding ascii
Get-Content -LiteralPath "$out\SHA256SUMS.txt"
