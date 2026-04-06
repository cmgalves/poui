ng build --configuration production

$FileZipName = ".\dist\proLab.zip"
$FileAppName = ".\dist\proLab.app"
$FileAppDest = "..\Protheus\resource\proLab.app"

$compress = @{
    LiteralPath= ".\dist\proLab\"
    CompressionLevel = "Fastest"
    DestinationPath = $FileZipName
}

Compress-Archive -Update @compress 

Move-Item -Force -Path $FileZipName $FileAppName

Copy-Item -Force $FileAppName $FileAppDest