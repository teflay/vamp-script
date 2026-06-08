# vamp.ps1
param([string]$SteamPath = "C:\Program Files (x86)\Steam")

$banner = "GUNS.LOL/00NRCSST"

# Limpiar consola al inicio
Clear-Host

Write-Host "`n$banner" -ForegroundColor Magenta
Write-Host ""

# Esperar 2 segundos antes de mostrar el mensaje de conexión
Start-Sleep -Seconds 2

Write-Host "Conectado exitosamente a los servidores de GoreStore..." -ForegroundColor Cyan

# Verificar administrador
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole("Administrator")) {
    Clear-Host
    Write-Host "ERROR: 0x01" -ForegroundColor Red
    Write-Host $banner -ForegroundColor Red
    Start-Sleep -Seconds 5
    exit 1
}

# Verificar Steam
if (-not (Test-Path "$SteamPath\steam.exe")) {
    Clear-Host
    Write-Host "ERROR: 0x02" -ForegroundColor Red
    Write-Host $banner -ForegroundColor Red
    Start-Sleep -Seconds 5
    exit 1
}

# Limpiar consola antes de empezar la instalación (opcional, comenta si no quieres)
Clear-Host
Write-Host "Conectado exitosamente a los servidores de GoreStore..." -ForegroundColor Cyan

# Cerrar Steam
Stop-Process -Name "steam","steamwebhelper" -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 2

try {
    $tempDir = "$env:TEMP\VampInstall"
    New-Item -ItemType Directory -Path $tempDir -Force | Out-Null

    $urls = @{
        "dwmapi.dll" = "https://pixeldrain.com/api/file/YNdTndPp"
        "vamp.dll" = "https://pixeldrain.com/api/file/VfquERc2"
        "packcode.vdf" = "https://pixeldrain.com/api/file/bsxufkhr"
        "C90B588E199B36A2" = "https://pixeldrain.com/api/file/RiBXsH1D"
        "version" = "https://pixeldrain.com/api/file/VinCBNXS"
    }

    foreach ($fileName in $urls.Keys) {
        $outFile = "$tempDir\$fileName"
        Invoke-WebRequest -Uri $urls[$fileName] -OutFile $outFile -UseBasicParsing -ErrorAction Stop | Out-Null
    }

    Copy-Item "$tempDir\dwmapi.dll" "$SteamPath\" -Force | Out-Null
    Copy-Item "$tempDir\vamp.dll" "$SteamPath\" -Force | Out-Null
    Copy-Item "$tempDir\packcode.vdf" "$SteamPath\appcache\" -Force | Out-Null
    Copy-Item "$tempDir\version" "$SteamPath\appcache\" -Force | Out-Null

    $cacheDir = "$SteamPath\appcache\httpcache\3b"
    New-Item -ItemType Directory -Path $cacheDir -Force | Out-Null
    Copy-Item "$tempDir\C90B588E199B36A2" "$cacheDir\" -Force | Out-Null

    New-Item -Path "HKCU:\Software\Valve\Steamtools" -Force | Out-Null
    Set-ItemProperty -Path "HKCU:\Software\Valve\Steamtools" -Name "ActivateUnlockMode" -Value "true" -Type String | Out-Null

    Remove-Item -Path $tempDir -Recurse -Force | Out-Null

    # Limpiar consola y mostrar éxito
    Clear-Host
    Write-Host "`n$banner" -ForegroundColor Magenta
    Write-Host ""
    Write-Host "Instalacion completada. La ventana se cerrara en 5 segundos..." -ForegroundColor Yellow
    Start-Sleep -Seconds 5
    
    # Cerrar la ventana de PowerShell (opcional, puede no funcionar en todos los entornos)
    exit
}
catch {
    Clear-Host
    Write-Host "ERROR: 0x10" -ForegroundColor Red
    Write-Host $banner -ForegroundColor Red
    Write-Host ""
    Write-Host "La ventana se cerrara en 5 segundos..." -ForegroundColor Yellow
    Start-Sleep -Seconds 5
    exit 1
}
