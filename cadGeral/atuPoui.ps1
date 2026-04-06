ng build --configuration production

$FileZipName = ".\dist\cadastros.zip"
$FileAppName = ".\dist\cadastros.app"
$FileAppDest = "E:\totvs\projetos\descarpack\POUI\resource\cadastros.app"
$FileAppLoc = "E:\totvs\projetos\local\POUI\.protheus\resource\cadastros.app"

$compress = @{
    LiteralPath= ".\dist\cadastros\"
    CompressionLevel = "Fastest"
    DestinationPath = $FileZipName
}

Compress-Archive -Update @compress 

Move-Item -Force -Path $FileZipName $FileAppName

Copy-Item -Force $FileAppName $FileAppDest
Copy-Item -Force $FileAppName $FileAppLoc