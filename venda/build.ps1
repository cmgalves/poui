ng build --configuration production

$FileZipName = ".\dist\portalVenda.zip"
$FileAppName = ".\dist\portalVenda.app"
$FileAppDest = ".\Protheus\resource\portalVenda.app"

$compress = @{
    LiteralPath= ".\dist\portalVenda\"
    CompressionLevel = "Fastest"
    DestinationPath = $FileZipName
}

Compress-Archive -Update @compress 

Move-Item -Force -Path $FileZipName $FileAppName

Copy-Item -Force $FileAppName $FileAppDest