
param(

    [ValidateSet("10","11","12","13","14","15")]
    [string]$PyMinor = "12",

    [switch]$All,         # Clean + Configure + Build + Install + Package + Tests
    [switch]$FromScratch, # Clean + Configure + Build
    [switch]$BuildOnly,   # Build uniquement
    [switch]$InstallOnly, # Install uniquement
    [switch]$Package,     # Packaging (wheel)
    [switch]$SetupVenv,   # Creation du venv doc/tests (Python python.org requis)
    [switch]$Tests,       # Tests CTest
    [switch]$ZipLegacy    # Zip of the install tree (legacy binary deliverable, J3c3)
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true

# --- LOCAL CONFIGURATION ------------------------------------------------------

$CondaEnvName = "CloudComPy3$PyMinor"
$CondaBase = "$Home/miniconda3"
$CondaRoot = "$CondaBase/envs/$CondaEnvName"
#$Qt6root = "C:/Qt/6.10.2/msvc2022_64"
$Qt6root = "$CondaRoot/Library"
$WorkRoot = "$Home/cloudComPy"
$SourceDir = "$WorkRoot/CloudComPy"
$BuildRoot = "$WorkRoot/build2026"
$InstallRoot = "$WorkRoot/install/$CondaEnvName"
$Configuration = "Release"
$BuildDir = "$BuildRoot/x64-$Configuration"
$corkDir = "$WorkRoot/cork"
$libiglDir = "$WorkRoot/libigl/libigl"
$fbxSdk = "C:/Program Files/Autodesk/FBX/FBX SDK/2020.3.9"
$PythonVenv = "$WorkRoot/venv3${PyMinor}doc"
$CloudCompareVersion = "2.14.beta"

# --- LOGGING & TIMING ---------------------------------------------------------

$Global:StepTimes = [ordered]@{}
$Global:LogFile = Join-Path $WorkRoot "build.log"

# Reset log file
if (Test-Path $Global:LogFile) { Remove-Item $Global:LogFile -Force }
New-Item -ItemType File -Path $Global:LogFile | Out-Null

function Write-Log($text) {
    Add-Content -Path $Global:LogFile -Value $text
}

function Write-Step($text, $color="Cyan") {
    [Console]::Out.Flush()
    Write-Host ""
    Write-Host $text -ForegroundColor $color
    Write-Log $text
}

function Start-Step($name) {
    $Global:StepTimes[$name] = [ordered]@{
        Start = Get-Date
        End   = $null
        Elapsed = $null
    }
    Write-Step "▶️  $name" "Yellow"
}

function End-Step($name) {
    $Global:StepTimes[$name].End = Get-Date
    $Global:StepTimes[$name].Elapsed = `
        ($Global:StepTimes[$name].End - $Global:StepTimes[$name].Start)

    $elapsed = $Global:StepTimes[$name].Elapsed
    $formatted = "{0:hh\:mm\:ss\.ff}" -f $elapsed
    $msg = "⏱️  Duration : $formatted"
    Write-Host $msg -ForegroundColor DarkGray
    Write-Log $msg
}

function Show-Summary {
    Write-Host ""
    Write-Host "======================" -ForegroundColor Cyan
    Write-Host "   BUILD SUMMARY      " -ForegroundColor Cyan
    Write-Host "======================" -ForegroundColor Cyan

    Write-Log ""
    Write-Log "======================"
    Write-Log "   BUILD SUMMARY      "
    Write-Log "======================"

    foreach ($k in $Global:StepTimes.Keys) {
        $t = $Global:StepTimes[$k].Elapsed
        $formatted = "{0:hh\:mm\:ss\.ff}" -f $t
        $line = ("{0,-20} {1}" -f $k, $formatted)
        Write-Host $line -ForegroundColor Green
        Write-Log $line
    }
}

# --- BUILD FUNCTIONS ----------------------------------------------------------

function Invoke-Clean {
    Start-Step "Clean"
    if (Test-Path $BuildDir) { Remove-Item -Recurse -Force $BuildDir }
    if (Test-Path $InstallRoot) { Remove-Item -Recurse -Force $InstallRoot }
    End-Step "Clean"
}

function Invoke-PrepareEnvironment {
    Start-Step "PrepareEnvironment"

    Clear-Host
    Write-Step "🐍 Conda Activation for Python 3.$PyMinor (Qt neutralized)" "Green"

    # Cleaning PATH / Qt Conda
    $env:PATH = ($env:PATH -split ';' | Where-Object { $_ -notmatch 'Library\\bin\\Qt' -and $_ -notmatch 'Library\\bin\\qt' }) -join ';'

    # Supress CMAKE_PREFIX_PATH from Conda
    Remove-Item Env:CMAKE_PREFIX_PATH -ErrorAction Ignore

    Write-Step "⚙️ MSVC Loading..." "Cyan"
    $vcvarsPath = "C:\Program Files\Microsoft Visual Studio\18\Community\VC\Auxiliary\Build\vcvars64.bat"
    $output = cmd /c "`"$vcvarsPath`" && set"

    $output | Select-String '^([^=]*)=(.*)$' | ForEach-Object {
        if ($_.Matches.Groups[1].Value -match '^(PATH|INCLUDE|LIB|LIBPATH|TMP|TEMP|CMAKE|C|CXX)') {
            Set-Item -Path "env:$($_.Matches.Groups[1].Value)" -Value $_.Matches.Groups[2].Value
        }
    }

    Write-Host "cl.exe: $(where.exe cl.exe 2>$null)" -ForegroundColor Green
    Write-Log "cl.exe: $(where.exe cl.exe 2>$null)"

    End-Step "PrepareEnvironment"
}

function Invoke-SetupVenv {
    Start-Step "SetupVenv"

    Write-Step "🐍 Creation of venv3${PyMinor}doc (doc/tests, python.org Python required)..." "Green"

    # Base Python : python.org officiel requis (pas le Python de l'environnement conda).
    # Gestionnaire d'installations python.org d'abord, puis emplacement historique.
    $pythonCandidates = @(
        "$env:LOCALAPPDATA\Python\pythoncore-3.$PyMinor-64\python.exe",
        "$env:LOCALAPPDATA\Programs\Python\Python3$PyMinor\python.exe"
    )
    $BasePython = $pythonCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
    if (-not $BasePython) {
        Write-Host "Error: python.org Python 3.$PyMinor not found. Tried:" -ForegroundColor Red
        $pythonCandidates | ForEach-Object { Write-Host "  $_" -ForegroundColor Red }
        Write-Log "SetupVenv: python.org Python 3.$PyMinor not found"
        exit 1
    }
    Write-Host "Base Python: $BasePython"
    Write-Log "SetupVenv base python: $BasePython"

    # Recreation complete du venv (meme regle que la chaine macOS, cible python_buildenv)
    if (Test-Path $PythonVenv) { Remove-Item -Recurse -Force $PythonVenv }
    & $BasePython -m venv $PythonVenv

    & "$PythonVenv/Scripts/python.exe" -m pip install --upgrade pip
    & "$PythonVenv/Scripts/python.exe" -m pip install numpy requests psutil scipy sphinx_rtd_theme numpy-quaternion cmake matplotlib build twine

    End-Step "SetupVenv"
}

function Invoke-Configure {
    Start-Step "Configure"

    if (Test-Path $BuildDir) { Remove-Item -Recurse -Force $BuildDir }
    New-Item -ItemType Directory -Force $BuildDir | Out-Null

    Write-Step "🔧 CMake configure for Python 3.$PyMinor..." "Green"

    conda list > "$SourceDir\building\conda-list_Windows11_3$PyMinor"

    $cmakeArgs = @(
        "-S$SourceDir",
        "-B$BuildDir",
        "-G", "Ninja",
        "-DCMAKE_BUILD_TYPE=$Configuration",
        "-DPYTHON_PREFERED_VERSION=3.$PyMinor",
        "-DPYMINOR=$PyMinor",
        "-DCLOUDCOMPARE_VERSION=$CloudCompareVersion",
        "-DCONDA_BASE_DIRECTORY=$CondaBase",
        "-DCONDA_ENV_NAME=$CondaEnvName",
        "-DCONDA_ROOT_DIRECTORY=$CondaRoot",
        "-DQt6_DIR=$Qt6root/lib/cmake/Qt6",
        "-DCMAKE_PREFIX_PATH=$Qt6root",
        "-DCMAKE_INSTALL_PREFIX=$InstallRoot",
        "-DCORK_INCLUDE_DIR:PATH=$corkDir/src",
        "-DCORK_RELEASE_LIBRARY_FILE=$corkDir/win/VS2022/x64/Release/wincork2022.lib",
        "-DDRACO_INCLUDE_DIRS=$condaRoot/Library/include",
        "-DDRACO_LIBRARIES=$condaRoot/Library/lib/draco.lib",
        "-DEIGEN_ROOT_DIR=$condaRoot/Library/include/eigen3",
        "-DFBX_SDK_INCLUDE_DIR=$fbxSdk/include",
        "-DFBX_SDK_LIBRARY_FILE=$fbxSdk/lib/x64/release/libfbxsdk-md.lib",
        "-DFBX_XML2_LIBRARY_FILE=$fbxSdk/lib/x64/release/libxml2.lib",
        "-DFBX_ZLIB_LIBRARY_FILE=$fbxSdk/lib/x64/release/zlib.lib",
        "-DLIBIGL_INCLUDE_DIR=$libiglDir/include",
        "-DLIBIGL_RELEASE_LIBRARY_FILE=$libiglDir/out/install/x64-Release/lib/igl.lib",
        "-DMPIR_INCLUDE_DIR=$corkDir/contrib/mpir-3.0-conda/lib/x64/Release",
        "-DMPIR_RELEASE_LIBRARY_FILE=$corkDir/contrib/mpir-3.0-conda/lib/x64/Release/mpir_static.lib",
        "-DOPENCASCADE_INC_DIR=$condaRoot/Library/include/opencascade",
        "-DOPENCASCADE_LIB_DIR=$condaRoot/Library/lib",
        "-DOPENCASCADE_DLL_DIR=$condaRoot/Library/bin",
        "-DOPENCASCADE_TBB_DLL_DIR=$condaRoot/Library/bin",
        "-DPYTHONVENV=$PythonVenv",
        "-DREPO_DIR=$SourceDir",
        "-DWORKROOT=$WorkRoot"
    )

    cmake --preset wheel-windows @cmakeArgs 2>&1 | Tee-Object -FilePath $Global:LogFile -Append

    End-Step "Configure"
}

function Invoke-Build {
    Start-Step "Build"
    Write-Step "🚀 Build..." "Green"

    Set-Location $BuildDir
    cmake --build . 2>&1 | Tee-Object -FilePath $Global:LogFile -Append
    Set-Location $SourceDir

    End-Step "Build"
}

function Invoke-Install {
    Start-Step "Install"
    Write-Step "📦 Install..." "Green"

    if (-not (Test-Path "$PythonVenv/Scripts/python.exe")) {
        Write-Host "Error: missing venv '$PythonVenv' (needed for documentation). Run: .\build.ps1 -SetupVenv -PyMinor=$PyMinor" -ForegroundColor Red
        exit 1
    }

    if (Test-Path $InstallRoot) { Remove-Item -Recurse -Force $InstallRoot }
    Set-Location $BuildDir
    cmake --install . 2>&1 | Tee-Object -FilePath $Global:LogFile -Append
    Set-Location $SourceDir

    End-Step "Install"
}

function Invoke-Package {
    Start-Step "Package"

    if (-not (Test-Path "$PythonVenv/Scripts/python.exe")) {
        Write-Host "Error: missing venv '$PythonVenv'. Run: .\build.ps1 -SetupVenv -PyMinor=$PyMinor" -ForegroundColor Red
        exit 1
    }

    # Write-Step "📦 Packaging CloudComPy..." "Cyan"

    # $timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
    # $packageName = "CloudComPy_${CondaEnvName}_$timestamp.7z"
    # $packagePath = Join-Path "$WorkRoot/install" $packageName

    # $sevenZip = "C:\Program Files\7-Zip\7z.exe"

    # & $sevenZip a -t7z -m0=lzma2 -mx=9 -mmt=on -ms=on $packagePath $InstallRoot `
    #     2>&1 | Tee-Object -FilePath $Global:LogFile -Append

    # Write-Host "🎉 Package generated : $packagePath" -ForegroundColor Green
    # Write-Log "Package generated : $packagePath"

    Write-Host "📦 Building wheel..." -ForegroundColor Cyan

    # Nettoyage
    if (Test-Path dist) { Remove-Item dist -Recurse -Force }
    # Menage du dossier build/ fantome (artefacts setuptools laisses a la
    # racine du depot par setup.py bdist ; le namespace package masque
    # pypa/build pour python -m build, incident du 29/11/2026, jalon J3a).
    if (Test-Path "$SourceDir\build") { Remove-Item "$SourceDir\build" -Recurse -Force }

    # Construction du wheel
    $venvActivate = Join-Path $PythonVenv "Scripts/Activate.ps1"
    & $venvActivate
    Copy-Item Windows/pyproject.toml pyproject.toml -Force
    Copy-Item Windows/setup.py setup.py -Force

    $Old = "CloudComPy312"
    $New = "CloudComPy3$PyMinor"

    $PyProject = Join-Path $SourceDir "pyproject.toml"

    (Get-Content $PyProject -Raw) `
        -replace $Old, $New |
        Set-Content $PyProject -Encoding UTF8

    python -m build --wheel

    # Vérification
    twine check dist\*.whl

    Write-Host "🎉 Wheel généré et vérifié !" -ForegroundColor Green

    Copy-Item dist\*.whl "$WorkRoot/install" -Force

    End-Step "Package"
}

function Invoke-ZipLegacy {
    Start-Step "ZipLegacy"
    Write-Step "📦 Zipping the install tree (legacy binary deliverable, J3c3)..." "Cyan"

    # nettoyage des __pycache__ (parite avec le tar Linux)
    Get-ChildItem -Path $InstallRoot -Recurse -Directory -Filter "__pycache__" -ErrorAction Ignore |
        Remove-Item -Recurse -Force -ErrorAction Ignore

    # menage de l egg-info : metadonnees setuptools ecrites dans l arbre
    # d install par le step wheel (package-dir de pyproject pointe dans
    # install/), inutiles dans le livrable (J3c3)
    $eggInfo = Join-Path $InstallRoot "cloudComPy.egg-info"
    if (Test-Path $eggInfo) { Remove-Item -Recurse -Force $eggInfo }

    $timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $zipName = "CloudComPy_${CondaEnvName}_Windows64_$timestamp.zip"
    $zipPath = Join-Path "$WorkRoot/install" $zipName

    if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
    Compress-Archive -Path $InstallRoot -DestinationPath $zipPath -Force

    Write-Host "🎉 Legacy zip generated : $zipPath" -ForegroundColor Green
    Write-Log "Legacy zip generated : $zipPath"

    End-Step "ZipLegacy"
}

function Invoke-Tests {
    Start-Step "Tests"
    Write-Step "🧪 Launching PythonAPI tests..." "Cyan"

    if (-not (Test-Path "$PythonVenv/Scripts/python.exe")) {
        Write-Host "Error: missing venv '$PythonVenv'. Run: .\build.ps1 -SetupVenv -PyMinor=$PyMinor" -ForegroundColor Red
        exit 1
    }

    $venvActivate = Join-Path $PythonVenv "Scripts/Activate.ps1"
    & $venvActivate

    $envDump = cmd /c "call `"$InstallRoot\cloudComPy\envCloudComPy.bat`" && set" `
        2>&1 | Tee-Object -FilePath $Global:LogFile -Append

    foreach ($line in $envDump) {
        if ($line -match '^(.*?)=(.*)$') {
            Set-Item -Path Env:$($matches[1]) -Value $matches[2]
        }
    }

    Write-Host "=== PATH ==="
    $env:PATH -split ';'
    Write-Host "`n=== PYTHONPATH ==="
    $env:PYTHONPATH -split ';'

    Push-Location (Join-Path $InstallRoot "cloudComPy/doc/PythonAPI_test")
    ctest --output-on-failure 2>&1 | Tee-Object -FilePath $Global:LogFile -Append

    Pop-Location
    Pop-Location

    Write-Host "🧪 Tests completed." -ForegroundColor Green
    Write-Log "Tests completed."

    End-Step "Tests"
}

# --- MAIN LOGIC ---------------------------------------------------------------

Invoke-PrepareEnvironment

if ($SetupVenv) {
    Invoke-SetupVenv
    Show-Summary
    exit
}

if ($All) {
    Invoke-Clean
    Invoke-SetupVenv
    Invoke-Configure
    Invoke-Build
    Invoke-Install
    Invoke-Package
    Invoke-Tests
    Show-Summary
    exit
}

if ($FromScratch) {
    Invoke-Clean
    Invoke-Configure
    Invoke-Build
    Show-Summary
    exit
}

if ($BuildOnly) {
    Invoke-Build
    Show-Summary
    exit
}

if ($InstallOnly) {
    Invoke-Install
    Show-Summary
    exit
}

if ($Package) {
    Invoke-Package
    Show-Summary
    exit
}

if ($ZipLegacy) {
    Invoke-ZipLegacy
    Show-Summary
    exit
}

if ($Tests) {
    Invoke-Tests
    Show-Summary
    exit
}

Write-Host "ℹ️ No switch provided. Use -All, -FromScratch, -BuildOnly, -InstallOnly, -Package, -SetupVenv, -ZipLegacy or -Tests. Add also -PyMinor=10|11|12|13|14|15 to specify the Python version." -ForegroundColor Yellow
