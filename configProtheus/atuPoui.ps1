$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

# Sempre executa relativo à pasta do script
Set-Location -Path $PSScriptRoot

# Build usando npx (não depende do ng global)
npx ng build --configuration production
if ($LASTEXITCODE -ne 0) {
    throw "Falha no build Angular (exit code $LASTEXITCODE)."
}

# Caminhos possíveis de saída (Angular pode gerar browser/)
$distRoot1 = Join-Path $PSScriptRoot "dist\configtp"
$distRoot2 = Join-Path $PSScriptRoot "dist\config-protheus"
$distRoot3 = Join-Path $PSScriptRoot "dist\configtp\browser"
$distRoot4 = Join-Path $PSScriptRoot "dist\config-protheus\browser"

$sourceFolder = @($distRoot3, $distRoot4, $distRoot1, $distRoot2) | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $sourceFolder) {
    throw "Pasta de build não encontrada em .\dist. Verifique o output do Angular."
}

$appFile  = Join-Path $PSScriptRoot "dist\configtp.app"
$appTemp  = Join-Path $PSScriptRoot "dist\configtp.tmp.app"
$appDest  = Join-Path $PSScriptRoot "..\.protheus\resource\configtp.app"
$entryPrefix = "configtp/"

# Garante pastas
New-Item -ItemType Directory -Force -Path (Split-Path $appFile) | Out-Null
New-Item -ItemType Directory -Force -Path (Split-Path $appDest) | Out-Null

# Compacta conteúdo da pasta de build com paths normalizados em '/' - em arquivo temporário
$sourceRoot = [System.IO.Path]::GetFullPath($sourceFolder)
if (-not $sourceRoot.EndsWith([System.IO.Path]::DirectorySeparatorChar)) {
    $sourceRoot += [System.IO.Path]::DirectorySeparatorChar
}

# Remove temp se existir
if (Test-Path $appTemp) {
    Remove-Item -Force $appTemp
}

# Cria o arquivo no temp primeiro
$fileStream = [System.IO.File]::Open($appTemp, [System.IO.FileMode]::Create)
$zipArchive = New-Object System.IO.Compression.ZipArchive($fileStream, [System.IO.Compression.ZipArchiveMode]::Create, $false)

try {
    foreach ($file in Get-ChildItem -Path $sourceFolder -Recurse -File) {
        $fullName = [System.IO.Path]::GetFullPath($file.FullName)
        $relativePath = $fullName.Substring($sourceRoot.Length).Replace('\', '/')
        $entryPath = $entryPrefix + $relativePath
        $entry = $zipArchive.CreateEntry($entryPath, [System.IO.Compression.CompressionLevel]::Optimal)
        $entryStream = $entry.Open()
        $inputStream = [System.IO.File]::OpenRead($fullName)

        try {
            $inputStream.CopyTo($entryStream)
        }
        finally {
            $inputStream.Dispose()
            $entryStream.Dispose()
        }
    }
}
finally {
    $zipArchive.Dispose()
    $fileStream.Dispose()
}

# Move temp para final com retry
$maxRetries = 5
$retryCount = 0
$moveSuccess = $false

while ($retryCount -lt $maxRetries -and -not $moveSuccess) {
    try {
        if (Test-Path $appFile) {
            Remove-Item -Force $appFile -ErrorAction Stop
        }
        Move-Item -Force -Path $appTemp -Destination $appFile -ErrorAction Stop
        $moveSuccess = $true
        Write-Host "OK: arquivo movido para $appFile"
    }
    catch {
        $retryCount++
        if ($retryCount -lt $maxRetries) {
            Write-Warning "Tentativa $retryCount/$($maxRetries): arquivo em uso, aguardando..."
            Start-Sleep -Milliseconds 500
        }
        else {
            # Se não conseguir mover, cria com timestamp
            $timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
            $appFileVersioned = Join-Path $PSScriptRoot "dist\configtp_$($timestamp).app"
            Move-Item -Force -Path $appTemp -Destination $appFileVersioned
            $appFile = $appFileVersioned
            Write-Warning "Arquivo $appFile continua bloqueado. Gerado com versão: $appFile"
            Write-Warning "Feche VS Code ou Protheus e copie manualmente para dist\configtp.app"
        }
    }
}

# Tenta publicar para o resource; se houver lock, avisa e continua
try {
    Copy-Item -Force -Path $appFile -Destination $appDest
    Write-Host "OK: arquivo publicado em $appDest"
}
catch {
    Write-Warning "Não foi possível publicar em $appDest. Motivo: $($_.Exception.Message)"
}

Write-Host "OK: arquivo gerado em $appFile"