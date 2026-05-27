ng build --configuration production

$FileZipName = ".\dist\fatManual.zip"
$FileAppName = ".\dist\fatManual.app"
$FileAppDest = "E:\totvs\projetos\descarpack\POUI\resource\fatManual.app"
$FileAppLoc = "E:\totvs\projetos\local\POUI\.protheus\resource\fatManual.app"

$compress = @{
    LiteralPath= ".\dist\fatManual\"
    CompressionLevel = "Fastest"
    DestinationPath = $FileZipName
}

Compress-Archive -Update @compress 

Move-Item -Force -Path $FileZipName $FileAppName

Copy-Item -Force $FileAppName $FileAppDest
Copy-Item -Force $FileAppName $FileAppLoc