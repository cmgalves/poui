ng build --configuration production

$FileZipName = ".\dist\fonteCtrl.zip"
$FileAppName = ".\dist\fonteCtrl.app"
$FileAppDest = "E:\totvs\projetos\descarpack\POUI\resource\fonteCtrl.app"

$compress = @{
    LiteralPath= ".\dist\fonteCtrl\"
    CompressionLevel = "Fastest"
    DestinationPath = $FileZipName
}

Compress-Archive -Update @compress 

Move-Item -Force -Path $FileZipName $FileAppName

Copy-Item -Force $FileAppName $FileAppDest