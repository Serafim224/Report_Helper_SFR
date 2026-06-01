$ErrorActionPreference = 'Stop'

$minimumMajor = 3
$minimumMinor = 10
$version = '3.13.13'
$baseUrl = "https://www.python.org/ftp/python/$version"

function Test-PythonVersion {
    param([string]$Command)
    try {
        $code = @"
import sys
raise SystemExit(0 if sys.version_info >= ($minimumMajor,$minimumMinor) else 1)
"@
        $p = Start-Process -FilePath $Command -ArgumentList @('-c', $code) -Wait -PassThru -WindowStyle Hidden -ErrorAction Stop
        return ($p.ExitCode -eq 0)
    } catch {
        return $false
    }
}

Write-Host 'Checking Python...'

foreach ($cmd in @('python', 'python3')) {
    if (Test-PythonVersion -Command $cmd) {
        Write-Host "Python is already available: $cmd"
        exit 0
    }
}

try {
    $py = Get-Command py -ErrorAction Stop
    $p = Start-Process -FilePath $py.Source -ArgumentList @('-3', '-c', "import sys; raise SystemExit(0 if sys.version_info >= (3,10) else 1)") -Wait -PassThru -WindowStyle Hidden
    if ($p.ExitCode -eq 0) {
        Write-Host 'Python is already available: py -3'
        exit 0
    }
} catch {}

$nativeArch = $env:PROCESSOR_ARCHITECTURE
$wowArch = $env:PROCESSOR_ARCHITEW6432
if ($nativeArch -eq 'ARM64' -or $wowArch -eq 'ARM64') {
    $fileName = "python-$version-arm64.exe"
} elseif ([Environment]::Is64BitOperatingSystem) {
    $fileName = "python-$version-amd64.exe"
} else {
    $fileName = "python-$version.exe"
}

$url = "$baseUrl/$fileName"
$tempDir = Join-Path $env:TEMP 'ReportHelperPythonInstall'
$installerPath = Join-Path $tempDir $fileName
$logPath = Join-Path $tempDir 'python_install.log'

New-Item -ItemType Directory -Force -Path $tempDir | Out-Null

Write-Host "Python was not found. Downloading: $url"

try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
} catch {}

try {
    Invoke-WebRequest -Uri $url -OutFile $installerPath -UseBasicParsing
} catch {
    Write-Host 'Download failed via Invoke-WebRequest. Trying BITS...'
    Start-BitsTransfer -Source $url -Destination $installerPath
}

if (!(Test-Path $installerPath)) {
    throw 'Installer file was not downloaded.'
}

$size = (Get-Item $installerPath).Length
if ($size -lt 10000000) {
    throw "Downloaded file is too small: $size bytes."
}

Write-Host 'Installing Python for current user...'
Write-Host 'This may take several minutes.'

$args = @(
    '/passive',
    'InstallAllUsers=0',
    'InstallLauncherAllUsers=0',
    'PrependPath=1',
    'Include_launcher=1',
    'Include_pip=1',
    'Include_test=0',
    'Shortcuts=0',
    "/log", "`"$logPath`""
)

$p = Start-Process -FilePath $installerPath -ArgumentList $args -Wait -PassThru
if ($p.ExitCode -ne 0 -and $p.ExitCode -ne 3010) {
    throw "Python installer failed. Exit code: $($p.ExitCode). Log: $logPath"
}

Write-Host 'Python installer finished. Verifying installation...'

$possibleRoots = @(
    (Join-Path $env:LocalAppData 'Programs\Python'),
    $env:ProgramFiles,
    ${env:ProgramFiles(x86)}
) | Where-Object { $_ -and (Test-Path $_) }

foreach ($root in $possibleRoots) {
    Get-ChildItem -Path $root -Directory -Filter 'Python3*' -ErrorAction SilentlyContinue | ForEach-Object {
        $exe = Join-Path $_.FullName 'python.exe'
        if (Test-Path $exe) {
            try {
                $v = & $exe -c "import sys; print(f'{sys.version_info.major}.{sys.version_info.minor}.{sys.version_info.micro}')"
                Write-Host "Found Python: $exe ($v)"
                & $exe -c "import sys; raise SystemExit(0 if sys.version_info >= (3,10) else 1)" | Out-Null
                if ($LASTEXITCODE -eq 0) {
                    Write-Host 'Python installation is ready.'
                    exit 0
                }
            } catch {}
        }
    }
}

foreach ($cmd in @('python', 'python3')) {
    if (Test-PythonVersion -Command $cmd) {
        Write-Host "Python installation is ready: $cmd"
        exit 0
    }
}

throw "Python was installed, but the current launcher did not find it. Try closing this window and starting Report Helper again. Log: $logPath"
