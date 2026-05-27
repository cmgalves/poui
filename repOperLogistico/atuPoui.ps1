ng build --configuration production

$FileZipName = ".\dist\repOperLogistico.zip"
$FileAppName = ".\dist\repOperLogistico.app"
$FileAppDest = "E:\totvs\projetos\descarpack\POUI\resource\repOperLogistico.app"
$FileAppLoc = "E:\totvs\projetos\local\POUI\.protheus\resource\repOperLogistico.app"

$compress = @{
    LiteralPath= ".\dist\repOperLogistico\"
    CompressionLevel = "Fastest"
    DestinationPath = $FileZipName
}

Compress-Archive -Update @compress 

Move-Item -Force -Path $FileZipName $FileAppName

Copy-Item -Force $FileAppName $FileAppDest
Copy-Item -Force $FileAppName $FileAppLoc