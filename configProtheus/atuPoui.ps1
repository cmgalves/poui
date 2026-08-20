ng build --configuration production

$FileZipName = ".\dist\configProtheus.zip"
$FileAppName = ".\dist\configProtheus.app"
$FileAppDest = "E:\totvs\projetos\descarpack\POUI\resource\configProtheus.app"
$FileAppLoc = "E:\totvs\projetos\local\POUI\.protheus\resource\configProtheus.app"

$compress = @{
    LiteralPath= ".\dist\configProtheus\"
    CompressionLevel = "Fastest"
    DestinationPath = $FileZipName
}

Compress-Archive -Update @compress 

Move-Item -Force -Path $FileZipName $FileAppName

Copy-Item -Force $FileAppName $FileAppDest
Copy-Item -Force $FileAppName $FileAppLoc