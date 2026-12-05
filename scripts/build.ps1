[CmdletBinding()]
param(
    [ValidateSet('debug', 'release')]
    [string]$Preset = 'release'
)

$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
Push-Location $root

try {
    if (-not $env:VCPKG_ROOT) {
        throw 'VCPKG_ROOT no está definido. Instala vcpkg y configura la variable de entorno antes de compilar.'
    }

    if (-not (Get-Command cl.exe -ErrorAction SilentlyContinue)) {
        $vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
        if (-not (Test-Path $vswhere)) {
            throw "No se encontró vswhere.exe en '$vswhere'. Instala Visual Studio 2022 Build Tools con la carga de trabajo C++."
        }

        $vsPath = & $vswhere -latest -products * `
            -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 `
            -property installationPath |
            Select-Object -First 1

        if (-not $vsPath) {
            throw 'No se encontró una instalación de Visual Studio con las herramientas de C++ para x64.'
        }

        Import-Module (Join-Path $vsPath 'Common7\Tools\Microsoft.VisualStudio.DevShell.dll')
        Enter-VsDevShell -VsInstallPath $vsPath -SkipAutomaticLocation `
            -DevCmdArguments '-arch=x64 -host_arch=x64' | Out-Null
    }

    Write-Host "Configurando el preset '$Preset'..." -ForegroundColor Cyan
    cmake --preset $Preset
    if ($LASTEXITCODE -ne 0) {
        throw "cmake --preset $Preset falló con código $LASTEXITCODE."
    }

    Write-Host "Compilando el preset '$Preset'..." -ForegroundColor Cyan
    cmake --build "build/$Preset"
    if ($LASTEXITCODE -ne 0) {
        throw "cmake --build falló con código $LASTEXITCODE."
    }

    $dll = Join-Path $root 'SKSE\Plugins\kxWhereAreYou.dll'
    if (Test-Path $dll) {
        Write-Host "DLL generada: $dll" -ForegroundColor Green
    } else {
        Write-Warning "La compilación terminó, pero no se encontró '$dll'."
    }
} finally {
    Pop-Location
}
