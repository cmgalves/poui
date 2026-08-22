#INCLUDE "SPEDNFE.CH" 		
#INCLUDE "PROTHEUS.CH"
#INCLUDE "APWIZARD.CH"
#INCLUDE "FILEIO.CH"
#INCLUDE "RPTDEF.CH"                                      
#INCLUDE "FWPrintSetup.CH"
#INCLUDE "TOTVS.CH"
#INCLUDE "PARMTYPE.CH"

user function ImpDanfe(cSerie, cDoc)

Local nFlags		:= 0	//Indica quais opcoes estarao disponiveis na configuracao da impressao
Local nDestination	:= 1	//SERVER
Local nOrientation	:= 1	//PORTRAIT
Local nPrintType	:= 6	//PDF
Local aDevice		:= {}
Local cFunAnt       := FunName()
Local cDirDanfe     := 'xDanfe\'

Default cFilNf := '94'
Default cSerie := '94'
Default cDoc   := '021660'

dbSelectArea('SF2')
dbSetOrder(1)
If !dbSeek(xFilial('SF2') + cDoc + cSerie)
	Conout('[IMPDANFE] Nota Fiscal Não Encontrada')
	Return()
EndIf
Conout('[IMPDANFE] Nota Fiscal Encontrada')

cIDEnt := '000001'

cFilePrint := "DANFE_" + AllTrim(SF2->F2_SERIE) + SF2->F2_DOC + DtoS(MSDate()) + StrTran(Time(),":","")

oDanfe := Nil
oSetup := Nil
lLoja := .T.
lAdjustToLegacy := .F.
lDisableSetup := .T.
cLocal := 'xDanfe\'
oDanfe := FWMSPrinter():New(cFilePrint + ".PD_"   , IMP_PDF, lAdjustToLegacy,'xDanfe\' , lDisableSetup)
 
oDanfe:SetResolution(72)
oDanfe:SetLandscape()
oDanfe:SetPaperSize(DMPAPER_A4)
oDanfe:SetMargin(10,10,10,10) // nEsquerda, nSuperior, nDireita, nInferior 
oDanfe:cPathPDF := 'c:\Danfe\'+dtos(date())+'\'
//oDanfe:nRemoteType := NO_REMOTE
MV_PAR05 := 2

nFlags := PD_ISTOTVSPRINTER + PD_DISABLEPAPERSIZE + PD_DISABLEPREVIEW + PD_DISABLEMARGIN // indica quais opcoes estarao disponiveis
oSetup := FWPrintSetup():New(nFlags, "DANFE")
oSetup:SetPropert(PD_PRINTTYPE   , nPrintType)
oSetup:SetPropert(PD_ORIENTATION , nOrientation)
oSetup:SetPropert(PD_DESTINATION , nDestination)
oSetup:SetPropert(PD_MARGIN      , {60,60,60,60})
oSetup:SetPropert(PD_PAPERSIZE   , 2)
oSetup:CQTDCOPIA := "01"

FWMsgRun(, {|| U_PrtNFeSEF(cIDEnt, Nil, Nil, oDanfe, oSetup, cFilePrint, lLoja) }, "Processando", "Gerando Danfe PDF "+cDoc+' '+cSerie)

return()

User Function MbGrDanf()

Local calias := ''
Local _cQuery := ''
Local aDocs := {}
Local lEnv := .F.
Local lCli := .F.
Local lGrp := .F.

If Empty(FunName())
    RPCSetEnv( '01','01', ,,,, {})
    SetFunName("MBGRDANF") 
    lEnv := .T.
EndIf

MakeDir('C:\Danfe\')

MakeDir('C:\Danfe\'+dtos(date())) 

If Pergunte( "IMPDANFE", .T. )

    If EMPTY( MV_PAR01 ) .OR. EMPTY( MV_PAR02 )
        MsgInfo( "Preencher todos os campos de Data!" )
        Return()
    EndIf    

    If MV_PAR02 < MV_PAR01 
        MsgInfo( "Data Final menor que Data Inicial." )
        Return()
    EndIf
    
    If EMPTY( MV_PAR03 ) .AND. EMPTY( MV_PAR05 )
        MsgInfo( "Favor Preencher Cliente ou Grupo de Cliente." )
        Return()
    EndIf

    If !EMPTY( MV_PAR03 ) .AND. EMPTY( MV_PAR04 )
        MsgInfo( "Favor Preencher Loja do Cliente." )
        Return()
    EndIf

    lCli := !Empty( MV_PAR03 )
    lGrp := !Empty( MV_PAR05 )


//F2_FILIAL+F2_DOC+F2_SERIE+F2_CLIENTE+F2_LOJA+F2_FORMUL+F2_TIPO CHAVE
cquery := "SELECT  F2_DOC DOC "
cQuery += "FROM SF2010 SF2, SA1010 SA1 "
cQuery += "WHERE F2_FILIAL = '01' AND A1_FILIAL = '  ' "
cQuery += "AND F2_CLIENT = A1_COD AND F2_LOJA = A1_LOJA "
cQuery += "AND F2_EMISSAO BETWEEN '" + DTOS(MV_PAR01) + "' AND '" + DTOS(MV_PAR02) + "' "
If lGrp
    cQuery += "AND A1_GRPVEN = '" + MV_PAR05 + "' "
Else 
    cQuery += "AND A1_COD + A1_LOJA = '" + MV_PAR03 + MV_PAR04 + "' "
EndIf

cQuery += "AND SF2.D_E_L_E_T_ = ' ' AND SA1.D_E_L_E_T_ = ' ' "
cAlias   := MpSysOpenQuery(cQuery)

While !(calias)->(Eof())
    aAdd(aDocs,(cAlias)->DOC)
    (cAlias)->(dbSkip())
Enddo

If Len(aDocs) == 0
    MsgInfo('Não foram encontrados documentos para impressão no período/cliente especificado.')
    Return()
Else
    MsgInfo('Serão gerada(s) '+Transform(Len(aDocs),'@E 999')+' Danfes')
EndIf

For i := 1 To Len(aDocs)
    U_ImpDanfe('01', aDocs[i])
Next i

EndIf

If lEnv
    RpcClearEnv()
EndIf

If MsgYesNo('<b>Danfes Geradas no diretório: '+'C:\Danfe\'+dtos(date())+"\<br> Abre para visualização ?","Exportação Danfe MB")
    ShellExecute("open",'C:\Danfe\'+dtos(date())+"\","","",1)
EndIf

Return()
