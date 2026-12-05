[CmdletBinding()]
param(
    [ValidateSet('debug', 'release')]
    [string]$Preset = 'release'
)

$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
Push-Location $root

try {
    $defaultVcpkgRoot = 'C:\dev\vcpkg'
    if (-not $env:VCPKG_ROOT -and (Test-Path (Join-Path $defaultVcpkgRoot 'vcpkg.exe'))) {
        $env:VCPKG_ROOT = $defaultVcpkgRoot
    }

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

    # DevShell de Visual Studio puede sobrescribir VCPKG_ROOT con el vcpkg incluido en Build Tools.
    # Preferimos el vcpkg instalado por el usuario (C:\dev\vcpkg) para usar el baseline/overlay del proyecto.
    $vcpkgToolchain = Join-Path $env:VCPKG_ROOT 'scripts\buildsystems\vcpkg.cmake'
    if ((-not (Test-Path $vcpkgToolchain)) -or ($env:VCPKG_ROOT -like '*\Microsoft Visual Studio\*')) {
        if (Test-Path (Join-Path $defaultVcpkgRoot 'scripts\buildsystems\vcpkg.cmake')) {
            Write-Host "Ajustando VCPKG_ROOT a '$defaultVcpkgRoot'..." -ForegroundColor Yellow
            $env:VCPKG_ROOT = $defaultVcpkgRoot
        }
    }

    $vcpkgToolchain = Join-Path $env:VCPKG_ROOT 'scripts\buildsystems\vcpkg.cmake'
    if (-not (Test-Path $vcpkgToolchain)) {
        throw "No se encontró el toolchain de vcpkg en '$vcpkgToolchain'. Revisa VCPKG_ROOT."
    }

    if (-not (Get-Command ninja -ErrorAction SilentlyContinue)) {
        $vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
        $vsPath = $null
        if (Test-Path $vswhere) {
            $vsPath = & $vswhere -latest -products * `
                -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 `
                -property installationPath |
                Select-Object -First 1
        }

        $ninja = $null
        if ($vsPath) {
            $ninjaDir = Join-Path $vsPath 'Common7\IDE\CommonExtensions\Microsoft\CMake\Ninja'
            if (Test-Path $ninjaDir) {
                $ninja = Get-ChildItem $ninjaDir -Filter ninja.exe -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
            }
        }

        if (-not $ninja) {
            throw "No se encontró 'ninja'. Instala Ninja o usa una Developer PowerShell de Visual Studio que lo incluya en PATH."
        }

        $env:PATH = "$($ninja.DirectoryName);$env:PATH"
        Write-Host "Ninja detectado en: $($ninja.FullName)" -ForegroundColor DarkGray
    }

    Write-Host "Usando VCPKG_ROOT: $env:VCPKG_ROOT" -ForegroundColor DarkGray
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
