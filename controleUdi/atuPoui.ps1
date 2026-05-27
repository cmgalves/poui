ng build --configuration production

$FileZipName = ".\dist\controleUdi.zip"
$FileAppName = ".\dist\controleUdi.app"
$FileAppDest = "E:\totvs\projetos\descarpack\POUI\resource\controleUdi.app"
$FileAppLoc = "E:\totvs\projetos\local\POUI\.protheus\resource\controleUdi.app"

$compress = @{
    LiteralPath= ".\dist\controleUdi\"
    CompressionLevel = "Fastest"
    DestinationPath = $FileZipName
}

Compress-Archive -Update @compress 

Move-Item -Force -Path $FileZipName $FileAppName

Copy-Item -Force $FileAppName $FileAppDest
Copy-Item -Force $FileAppName $FileAppLoc