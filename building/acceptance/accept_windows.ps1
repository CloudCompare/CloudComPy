<#
accept_windows.ps1 - Acceptance d un livrable CloudComPy sous Windows (wheel ou legacy)

Sequence encodee (lecon j4d-17) : venv vierge, deps Python, environnement legacy,
import cloudComPy + rapport des plugins, suite ctest, verdict PASS/FAIL et log date.

Usage :
  .\building\acceptance\accept_windows.ps1 -Mode wheel  -Path dist\cloudcompy-2.14.0-cp312-cp312-win_amd64.whl
  .\building\acceptance\accept_windows.ps1 -Mode legacy -Path C:\...\CloudComPy312\cloudComPy

  -Mode        : wheel ou legacy
  -Path        : fichier .whl, ou dossier legacy qui contient envCloudComPy.bat
  -PyMinor     : version mineure de Python (12 par defaut)
  -PythonExe   : chemin explicite du python si le lanceur py ne resout pas la version
  -ExcludeViewer : exclut PYCC_test051|PYCC_test057 (mode sans ecran, comme la CI)

Prerequis : python 3.<PyMinor> et ctest sur le PATH.
Verifications manuelles hors script : GUI, doc (cc.launchDoc), dialogues parasites.
#>
param(
    [Parameter(Mandatory = $true)][ValidateSet("wheel", "legacy")][string]$Mode,
    [Parameter(Mandatory = $true)][string]$Path,
    [int]$PyMinor = 12,
    [string]$PythonExe = "",
    [switch]$ExcludeViewer
)

$ErrorActionPreference = "Stop"

$WorkDir  = Join-Path (Get-Location) "accept_work"
$VenvDir  = Join-Path $WorkDir "venv3$PyMinor$Mode"
$VenvPy   = Join-Path $VenvDir "Scripts\python.exe"
$VenvBin  = Join-Path $VenvDir "Scripts"
$LogDir   = Join-Path $WorkDir "logs"
New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
$Stamp    = Get-Date -Format "yyyyMMdd_HHmmss"
# log PENDING pendant le run, renomme au verdict (date en prefix pour le tri par nom)
$LogFile = Join-Path $LogDir "${Stamp}_PENDING_accept_windows_${Mode}_${PyMinor}.log"

function Log([string]$msg) {
    $line = "{0} {1}" -f (Get-Date -Format "HH:mm:ss"), $msg
    Write-Host $line
    Add-Content -Path $LogFile -Value $line
}

# 1. resolution de l interpreteur Python
$py = $null
if ($PythonExe) {
    $py = $PythonExe
} else {
    # lanceur py : ancienne syntaxe -3.<mineur>, sinon -V:3.<mineur> (nouveau gestionnaire)
    foreach ($spec in @("-$PyMinor", "-V:3.$PyMinor")) {
        $out = & py $spec -c "import sys; print(sys.executable)" 2>$null
        if ($LASTEXITCODE -eq 0 -and $out) { $py = "$out"; break }
    }
    if (-not $py) {
        $fallback = Join-Path $env:LOCALAPPDATA "Python\pythoncore-$PyMinor-64\python.exe"
        if (Test-Path $fallback) { $py = $fallback }
    }
}
if (-not $py -or -not (Test-Path $py)) {
    throw "Python 3.$PyMinor introuvable ; preciser -PythonExe <chemin de python.exe>"
}
if (-not (Get-Command ctest -ErrorAction SilentlyContinue)) {
    throw "ctest introuvable sur le PATH (CMake requis)"
}

# 2. venv vierge (recree a chaque lancee : reproductible)
Log "interpreteur : $py"
Log "creation du venv vierge : $VenvDir"
if (Test-Path $VenvDir) { Remove-Item -Recurse -Force $VenvDir }
& $py -m venv $VenvDir
if ($LASTEXITCODE -ne 0) { throw "echec de la creation du venv" }

# 3. dependances Python (lecon j4d-17 : le legacy n embarque rien)
if ($Mode -eq "wheel") {
    if (-not (Test-Path $Path)) { throw "wheel introuvable : $Path" }
    Log "pip install du wheel (+ dependances automatiques) : $Path"
    & $VenvPy -m pip install --quiet $Path
    if ($LASTEXITCODE -ne 0) { throw "echec pip install du wheel" }
    # matplotlib : dependance de test022, pas forcement declaree par le wheel
    & $VenvPy -m pip install --quiet matplotlib
    if ($LASTEXITCODE -ne 0) { throw "echec pip install matplotlib" }
    $env:PATH = "$VenvBin;" + $env:PATH
} else {
    $root = (Get-Item $Path).FullName
    if (-not (Test-Path (Join-Path $root "envCloudComPy.bat"))) {
        throw "envCloudComPy.bat absent dans : $root"
    }
    Log "pip install des dependances (le legacy n embarque rien)"
    & $VenvPy -m pip install --quiet numpy numpy-quaternion psutil requests matplotlib
    if ($LASTEXITCODE -ne 0) { throw "echec pip install des dependances" }
    # reproduction de envCloudComPy.bat pour la session (vars heritees par ctest)
    $env:PYTHONPATH = "$root\..;$root;$root\doc\PythonAPI_test;" + $env:PYTHONPATH
    $env:PATH = "$root;$root\plugins;$VenvBin;" + $env:PATH
    Log "environnement legacy pose (PYTHONPATH/PATH), root : $root"
}

# 4. import cloudComPy + rapport des plugins (informatif)
$PluginCode = @'
import cloudComPy as cc
print("import cloudComPy OK :", cc.__file__)
for name in ("isPluginPCL", "isPluginDraco", "isPluginFbx", "isPluginHoughNormals",
             "isPluginRANSAC_SD", "isPluginCanupo", "isPluginCSF", "isPluginHPR",
             "isPluginPCV", "isPluginPoissonRecon", "isPluginSRA", "isPluginM3C2",
             "isPluginMeshBoolean", "isPluginCork"):
    f = getattr(cc, name, None)
    if f is not None:
        print("  {0} : {1}".format(name, f()))
'@
& $VenvPy -c $PluginCode 2>&1 | ForEach-Object { Log "$_" }
if ($LASTEXITCODE -ne 0) { throw "import cloudComPy en echec" }

# 5. suite de tests (ctest pilote directement, code retour exploite)
# NB : l import de cloudComPy imprime des diagnostics sur stdout (chemins sys.path,
# traces de plugins) : la derniere ligne de stdout est notre chemin, pas la premiere.
$outLines = & $VenvPy -c "import os, cloudComPy; print(os.path.join(os.path.dirname(cloudComPy.__file__), 'doc', 'PythonAPI_test'))"
$testDir = "$($outLines | Select-Object -Last 1)".Trim()
if (-not (Test-Path $testDir)) { throw "repertoire de tests introuvable : $testDir" }
Log "suite de tests dans : $testDir"

$ctestArgs = @("--output-on-failure")
if ($ExcludeViewer) { $ctestArgs += @("-E", "PYCC_test051|PYCC_test057") }
Push-Location $testDir
& ctest @ctestArgs 2>&1 | ForEach-Object { Write-Host $_; Add-Content -Path $LogFile -Value "$_" }
$code = $LASTEXITCODE
Pop-Location

# 6. verdict (log renomme : date_OK_accept_<os>_<mode>_<mineur>.log)
$status = "FAIL"
if ($code -eq 0) { $status = "OK" }
$finalLogName = "${Stamp}_${status}_accept_windows_${Mode}_${PyMinor}.log"
Rename-Item -Path $LogFile -NewName $finalLogName
# la fonction Log ecrit via $LogFile : reassigner AVANT la derniere ecriture,
# sinon Add-Content recree le fichier PENDING avec la ligne de verdict
$LogFile = Join-Path $LogDir $finalLogName
Log "ACCEPTANCE $status ($Mode) - log : $LogFile"
exit $code
