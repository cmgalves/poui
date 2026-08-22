#Include "Protheus.ch"

User Function GrnMntFtp()

Local aFtp := {}

aadd(aFtp, {'192.185.211.86', 'afv@plasticosmb.online', 'Pl@sticos', '/guarani/out'})

oFTPHandle := tFtpClient():New()
oFTPHandle:bFireWallMode := .T.

nRet := oFTPHandle:FTPConnect(aFtp[1][1],,aFtp[1][2],aFtp[1][3])
sRet := oFTPHandle:GetLastResponse()

Conout( sRet )

If (nRet != 0)
    Conout( "Falha ao conectar" )
    Return .F.
Else
    Conout('============================ Conectado com '+aFtp[1][1])
EndIf

nRet := oFTPHandle:ChDir(aFtp[1][4])
varinfo("Chdir ret",nRet)
sRet := oFTPHandle:GetLastResponse()
aFiles := oFTPHandle:Directory("*")

For f := 1 to Len(aFiles)
    aCont := aFiles[f]
    If aCont[1]!='.'
        If acont[5]=="D"
            oFTPHandle:ChDir(aCont[1])
            aArqs := oFTPHandle:Directory("*")
        EndIf
    EndIf
    nTam := Len(aCont)
Next f

Return()


