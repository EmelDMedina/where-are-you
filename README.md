# Where Are You?

Mod para **Skyrim Special Edition** que permite buscar, localizar y ejecutar acciones sobre PNJs dentro del juego mediante un plugin SKSE y scripts de Papyrus.

- Página del mod: [Nexus Mods - Where Are You?](https://www.nexusmods.com/skyrimspecialedition/mods/76063)
- Versión actual: `2.0.2`
- Licencia: [MIT](LICENSE)

## Características

- **Búsqueda de PNJs** por nombre, con opción de usar expresiones regulares.
- **Listado de resultados configurable**: cantidad máxima, orden alfabético y formato de entrada.
- **Menú de comandos** para el PNJ seleccionado, en modo **rueda** o **lista**.
- **Comandos disponibles**:
  - `Stats`: abre el menú de estadísticas del PNJ.
  - `Info`: muestra información resumida del PNJ.
  - `Enable/Disable`: habilita o deshabilita al PNJ.
  - `Inventory`: abre el inventario del PNJ.
  - `Teleport`: teletransporta al PNJ hacia el jugador.
  - `Visit`: teletransporta al jugador hacia el PNJ.
  - `Track/Untrack`: añade o quita un marcador de seguimiento en la misión.
  - `Do Favor`: hace que el PNJ realice un favor.
- **Seguimiento de PNJs** mediante alias de misión, con opciones para activar la misión, notificar al morir y quitar el marcador al morir.
- **Atajos de teclado** configurables para buscar, abrir comandos, rastrear/desrastrear y pedir favor, con modificadores `Ctrl`, `Shift` y `Alt`.
- **Integración con consola**: opción para seleccionar automáticamente en consola el PNJ encontrado.
- **Configuración por MCM** mediante MCM Helper, incluyendo iconos, color de rueda, formato de búsqueda y visibilidad de comandos.

## Requisitos

### En el juego

- [Skyrim Script Extender (SKSE64)](https://skse.silverlock.org/)
- [SkyUI](https://www.nexusmods.com/skyrimspecialedition/mods/12604)
- [MCM Helper](https://www.nexusmods.com/skyrimspecialedition/mods/53000)
- [UIExtensions](https://www.nexusmods.com/skyrimspecialedition/mods/17561)
- `kxWhereAreYou.esp`

### Para compilar

- [Visual Studio 2022 Build Tools](https://visualstudio.microsoft.com/) con la carga de trabajo **Desktop development with C++**.
- [CMake](https://cmake.org/) 3.21 o superior.
- [Git](https://git-scm.com/) (necesario para que vcpkg descargue el registro y el puerto local).
- [vcpkg](https://github.com/microsoft/vcpkg).
- Variable de entorno `VCPKG_ROOT` apuntando a la instalación de vcpkg.

Dependencias gestionadas por vcpkg:

- `commonlibsse-ng` (se compila desde el puerto local `vcpkg-ports/commonlibsse-ng`, que usa **CommonLibSSE-NG v15.5.0**).
- `simpleini`.

## Compatibilidad con Skyrim 1.7.104 y SKSE 2.3.1

Las versiones recientes de SKSE (2.3.1 y posteriores) exigen que los plugins nativos indiquen explícitamente que usan **Address Library Format 5**. Un DLL compilado con una versión antigua de CommonLibSSE-NG no incluye ese indicador y SKSE lo rechaza con:

```text
kxWhereAreYou.dll: must be recompiled for new address library
```

Este proyecto se ha actualizado para compilar con **CommonLibSSE-NG v15.5.0**, que genera automáticamente la declaración:

- `versionIndependenceEx = AddressLibraryV5 | NoStructUse` (`0x3`).
- `versionIndependence = AddressLibrary` (para que SKSE use `versionlib-*.bin`).

Por eso es obligatorio **recompilar el DLL**; no basta con copiar el DLL antiguo. El juego debe ser **Skyrim Special Edition/AE 1.7.104** (no existe una versión `1.7.10`) y debes tener instalada la **Address Library for SKSE Plugins** correspondiente a esa versión. El archivo que carga CommonLibSSE-NG es:

```text
Data\SKSE\Plugins\versionlib-1-7-104-0.bin
```

Si tu `SkyrimSE.exe` es `1.7.99.0`, el archivo será `versionlib-1-7-99-0.bin`; CommonLibSSE-NG selecciona el nombre según la versión detectada.

## Compilación

### Plugin SKSE (C++)

El proyecto usa **CommonLibSSE-NG**, C++23 y presets de CMake para Windows/x64. La guía siguiente usa únicamente **PowerShell** y descargas directas, sin `winget`.

#### 1. Verificar la versión de Skyrim

Abre PowerShell y ejecuta:

```powershell
$skyrim = 'C:\Program Files (x86)\Steam\steamapps\common\Skyrim Special Edition\SkyrimSE.exe'
(Get-Item $skyrim).VersionInfo.FileVersion
```

Debe mostrar `1.7.104.0` (o `1.7.99.0`). Si muestra otra versión, ajusta la Address Library y el nombre de `versionlib-*.bin`.

#### 2. Instalar Visual Studio 2022 Build Tools

Ejecuta PowerShell **como Administrador**. Estos comandos descargan el instalador oficial y lo ejecutan en modo silencioso:

```powershell
$vsInstaller = Join-Path $env:TEMP 'vs_BuildTools.exe'
Invoke-WebRequest 'https://aka.ms/vs/17/release/vs_BuildTools.exe' -OutFile $vsInstaller

Start-Process -FilePath $vsInstaller -Wait -ArgumentList @(
    '--quiet',
    '--wait',
    '--norestart',
    '--nocache',
    '--installPath', 'C:\BuildTools',
    '--add', 'Microsoft.VisualStudio.Workload.VCTools',
    '--includeRecommended'
)
```

Al terminar, cierra y vuelve a abrir PowerShell para que se actualicen las variables de entorno. Si el instalador pide reiniciar, hazlo antes de continuar.

#### 3. Instalar CMake y Git sin winget

Descarga la última versión desde GitHub y ejecuta el instalador silencioso:

```powershell
# CMake
$cmakeRelease = Invoke-RestMethod 'https://api.github.com/repos/Kitware/CMake/releases/latest'
$cmakeAsset = $cmakeRelease.assets |
    Where-Object { $_.name -match '^cmake-.*-windows-x86_64\.msi$' } |
    Select-Object -First 1
$cmakeMsi = Join-Path $env:TEMP $cmakeAsset.name
Invoke-WebRequest $cmakeAsset.browser_download_url -OutFile $cmakeMsi
Start-Process msiexec.exe -Wait -ArgumentList "/i `"$cmakeMsi`" /qn /norestart ADD_CMAKE_TO_PATH=System"

# Git for Windows
$gitRelease = Invoke-RestMethod 'https://api.github.com/repos/git-for-windows/git/releases/latest'
$gitAsset = $gitRelease.assets |
    Where-Object { $_.name -match '^Git-.*-64-bit\.exe$' -and $_.name -notmatch 'Portable' } |
    Select-Object -First 1
$gitExe = Join-Path $env:TEMP $gitAsset.name
Invoke-WebRequest $gitAsset.browser_download_url -OutFile $gitExe
Start-Process $gitExe -Wait -ArgumentList '/VERYSILENT','/NORESTART','/NOCANCEL','/SP-','/CLOSEAPPLICATIONS','/RESTARTAPPLICATIONS'
```

Cierra y vuelve a abrir PowerShell. Comprueba las versiones:

```powershell
cmake --version
git --version
```

> Si la API de GitHub limita las peticiones, descarga CMake y Git manualmente desde sus páginas oficiales. Para CMake marca la opción **Add CMake to the system PATH**.

#### 4. Instalar vcpkg

```powershell
New-Item -ItemType Directory -Force C:\dev | Out-Null
git clone https://github.com/microsoft/vcpkg.git C:\dev\vcpkg
& C:\dev\vcpkg\bootstrap-vcpkg.bat

[Environment]::SetEnvironmentVariable('VCPKG_ROOT', 'C:\dev\vcpkg', 'User')
$env:VCPKG_ROOT = 'C:\dev\vcpkg'
```

#### 5. Obtener el proyecto

Si aún no tienes el repositorio en la VM:

```powershell
git clone <URL_DEL_REPOSITORIO> C:\dev\where-are-you
cd C:\dev\where-are-you
```

Si ya lo tienes, simplemente entra en su carpeta. Tras actualizar el proyecto, borra las carpetas de compilación antiguas para evitar que vcpkg reutilice el CommonLibSSE anterior:

```powershell
Remove-Item -Recurse -Force build, vcpkg_installed -ErrorAction SilentlyContinue
```

#### 6. Cargar el entorno de Visual Studio en PowerShell

Si usas **Developer PowerShell for VS 2022**, puedes saltar este paso. Desde una PowerShell normal, ejecuta:

```powershell
$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
$vsPath = & $vswhere -latest -products * `
    -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 `
    -property installationPath

Import-Module (Join-Path $vsPath 'Common7\Tools\Microsoft.VisualStudio.DevShell.dll')
Enter-VsDevShell -VsInstallPath $vsPath -SkipAutomaticLocation `
    -DevCmdArguments '-arch=x64 -host_arch=x64'
```

Comprueba que el compilador esté disponible:

```powershell
cl
```

Debe mostrar la versión de MSVC. Si no lo hace, revisa que la ruta de `vswhere.exe` y la instalación de Visual Studio sean correctas.

#### 7. Configurar y compilar

Usa el script incluido (recomendado, porque corrige `VCPKG_ROOT` y localiza `ninja` si Visual Studio lo tiene instalado pero no está en el `PATH`):

```powershell
cd C:\dev\where-are-you
.\scripts\build.ps1 -Preset release
```

Si prefieres hacerlo manualmente:

```powershell
cd C:\dev\where-are-you
$env:VCPKG_ROOT = 'C:\dev\vcpkg'   # importante: evita el vcpkg incluido en Visual Studio

# Si cmake dice que no encuentra Ninja:
$ninja = Get-ChildItem 'C:\BuildTools\Common7\IDE\CommonExtensions\Microsoft\CMake\Ninja' -Filter ninja.exe -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
if ($ninja) { $env:PATH = "$($ninja.DirectoryName);$env:PATH" }

Remove-Item -Recurse -Force .\build\release, .\vcpkg_installed -ErrorAction SilentlyContinue
cmake --preset release
cmake --build build/release
```

La primera configuración descarga y compila CommonLibSSE-NG y sus dependencias, por lo que puede tardar entre 15 y 30 minutos y requiere conexión a Internet. Las siguientes compilaciones son mucho más rápidas.

> **Importante:** abre PowerShell y ejecuta estos comandos dentro de la carpeta del proyecto (`C:\dev\where-are-you`). No ejecutes `cmake --preset release` desde `C:\Windows\System32`.
>
> **Si ves `CMAKE_MAKE_PROGRAM is not set / Ninja` o `builtin-baseline ... not a valid commit`:** normalmente PowerShell está usando el `vcpkg` que trae Visual Studio (`C:\Program Files (x86)\Microsoft Visual Studio\...`) en lugar de `C:\dev\vcpkg`. Usa `scripts/build.ps1` o fuerza `$env:VCPKG_ROOT='C:\dev\vcpkg'` y borra `build/release` y `vcpkg_installed` antes de volver a configurar.

#### 8. Verificar la salida

El DLL se genera en:

```text
SKSE\Plugins\kxWhereAreYou.dll
```

y también queda en `build\release\kxWhereAreYou.dll`. El proyecto copia automáticamente el DLL a `SKSE\Plugins\` dentro de la carpeta del proyecto. Si defines la variable `SKYRIM_MODS_FOLDER`, también se copia a `<SKYRIM_MODS_FOLDER>\<nombre-del-proyecto>\SKSE\Plugins\`.

#### 9. Instalar en el juego

Copia el DLL recién compilado a:

```text
<Skyrim>\Data\SKSE\Plugins\kxWhereAreYou.dll
```

Asegúrate de tener:

- **SKSE64 2.3.1** o superior para Skyrim 1.7.104.
- **Address Library for SKSE Plugins** para la versión exacta de tu `SkyrimSE.exe`.
- El resto del mod: `kxWhereAreYou.esp`, scripts, MCM e interfaz.

El log del plugin se escribe en:

```text
Documentos\My Games\Skyrim Special Edition\SKSE\kxWhereAreYou.log
```

Si el error `must be recompiled for new address library` sigue apareciendo, revisa que estás cargando el DLL nuevo (fecha y hora del archivo) y que la Address Library corresponde a `1.7.104`.

### Scripts de Papyrus

Los scripts fuente están en `Scripts/Source/`. El empaquetado de Papyrus se define en `kxWhereAreYou.ppj`.

- `compile-papyrus.bat` usa [Pyro](https://github.com/fireundubh/pyro) y requiere las variables `PYRO_PATH`, `PPJ_FILE` y `GAME_PATH`.
- El archivo `.ppj` incluye imports para SKSE, UIExtensions, MCM Helper SDK y los scripts del juego.
- El empaquetado puede generar el `.bsa` y un `.zip` en `dist/`, según la configuración del proyecto Papyrus.

`kxWhereAreYou.ppj` contiene rutas de desarrollo de ejemplo (`C:\Development\...`). Antes de compilar los scripts, edita las variables `GameRoot` e `ImportsFolder` para que apunten a las rutas de tu VM. Por ejemplo:

```xml
<Variable Name="GameRoot"      Value="C:\Program Files (x86)\Steam\steamapps\common\Skyrim Special Edition"/>
<Variable Name="ImportsFolder" Value="C:\MO2\mods"/>
```

Después, desde PowerShell:

```powershell
$env:PYRO_PATH = 'C:\dev\pyro'
$env:PPJ_FILE  = 'C:\dev\where-are-you\kxWhereAreYou.ppj'
$env:GAME_PATH = 'C:\Program Files (x86)\Steam\steamapps\common\Skyrim Special Edition'
& .\compile-papyrus.bat
```

La compilación del DLL C++ no necesita compilar Papyrus si ya tienes los `.pex` del mod.

## Configuración

La configuración se expone en el MCM de **Where Are You?**. Los valores por defecto están en `MCM/Config/kxWhereAreYou/settings.ini`; los cambios del usuario se guardan en el override generado por MCM Helper.

### Ajustes destacados

| Sección | Ajuste | Descripción | Valor por defecto |
|---|---|---|---|
| Search | `uMaxResultCount` | Máximo de PNJs en resultados | `10` |
| Search | `bSortResults` | Ordenar resultados | `true` |
| Search | `bUseRegex` | Usar expresiones regulares | `false` |
| Search | `sEntryFormat` | Formato de cada entrada | `[name]|[refid]~[mod]` |
| Commands | `uVisualizationType` | Visualización: rueda (`0`) o lista (`1`) | `0` |
| Commands | `bKeepOpened` | Mantener abierto el menú de comandos | `false` |
| Track | `bAlwaysActivateQuest` | Activar la misión de seguimiento | `true` |
| Track | `bNotifyOnDeath` | Notificar muerte de PNJ rastreado | `true` |
| Track | `bRemoveTrackingOnDeath` | Quitar marcador al morir | `true` |
| Teleport | `fRange` | Distancia de teletransporte | `100.0` |
| DoFavor | `bOnlyFollowers` | Solo seguidores pueden hacer favores | `true` |
| Console | `bAutoPickByRefId` | Seleccionar PNJ en consola | `false` |
| Hotkeys | `uSearchKey` | Atajo de búsqueda | `61` (F3) |

### Variables de formato de búsqueda

Puedes usar estas variables en `sEntryFormat`:

- `[name]`
- `[refid]`
- `[baseid]`
- `[mod]`
- `[race]`
- `[gender]`
- `[location]`
- `[tracking]`

## Estructura del proyecto

```text
.
├── CMakeLists.txt              # Configuración principal de CMake
├── CMakePresets.json           # Presets de compilación
├── cmake/                      # Listas de fuentes/headers y funciones de despliegue
├── vcpkg-ports/                # Puerto local de CommonLibSSE-NG v15.5.0
├── scripts/                    # Scripts de compilación en PowerShell
├── src/                        # Plugin SKSE en C++
│   ├── Main.cpp                # Punto de entrada del plugin
│   ├── Papyrus.cpp/.h          # Funciones nativas expuestas a Papyrus
│   ├── Settings.cpp/.h         # Lectura de ajustes MCM
│   ├── UI.cpp/.h               # Mensajes y consola
│   ├── Logging.cpp/.h          # Configuración de logs
│   └── Utils.cpp/.h            # Utilidades de cadenas
├── Scripts/Source/             # Scripts Papyrus
├── MCM/Config/kxWhereAreYou/   # Configuración e interfaz MCM
├── Interface/kxWhereAreYou/    # Recursos de interfaz
├── kxWhereAreYou.esp           # Plugin del juego
├── kxWhereAreYou.ppj           # Proyecto de compilación/empaquetado Papyrus
├── vcpkg.json                  # Dependencias C++
└── CHANGELOG.md                # Historial de cambios
```

## Detalles de implementación

- El plugin nativo se registra como `kxWhereAreYou` y expone funciones a Papyrus bajo la clase `kxWhereAreYouNative`.
- La búsqueda recorre los formularios cargados y filtra PNJs únicos por nombre o regex.
- Los comandos se construyen dinámicamente según la configuración del MCM y el estado del PNJ.
- El teletransporte puede pedir confirmación para habilitar PNJs desactivados antes de moverlos.
- Los scripts Papyrus gestionan atajos, UI, seguimiento por alias y acciones invocadas desde el plugin.

## Créditos

- Autor: [k0mp1ex](https://github.com/k0mp1ex)
- Basado originalmente en la plantilla de [SkyrimScripting/SKSE_Template_HelloWorld](https://github.com/SkyrimScripting/SKSE_Template_HelloWorld) por [mrowrpr](https://github.com/mrowrpurr).

## Licencia

Este proyecto se distribuye bajo la licencia [MIT](LICENSE).  
Se recomienda no publicar versiones del plugin sin hacer disponible el código fuente.