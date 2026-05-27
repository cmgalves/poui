ng build --configuration production

$FileZipName = ".\dist\controleEndereco.zip"
$FileAppName = ".\dist\controleEndereco.app"
$FileAppDest = "E:\totvs\projetos\descarpack\POUI\resource\controleEndereco.app"
$FileAppLoc = "E:\totvs\projetos\local\POUI\.protheus\resource\controleEndereco.app"

$compress = @{
    LiteralPath= ".\dist\controleEndereco\"
    CompressionLevel = "Fastest"
    DestinationPath = $FileZipName
}

Compress-Archive -Update @compress 

Move-Item -Force -Path $FileZipName $FileAppName

Copy-Item -Force $FileAppName $FileAppDest
Copy-Item -Force $FileAppName $FileAppLoc