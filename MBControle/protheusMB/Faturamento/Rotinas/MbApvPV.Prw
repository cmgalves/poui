#include "Protheus.ch"

User Function GrvZZ5(cPedido, lSimula, cXFil)

Local aArea    := GetArea()
Local dDtEntr  := Date()
Local cHrEntr  := Time()
Local cIdCli   := ''
Local nLcCli   := 0
Local nTitAber := 0
Local nTitAtr  := 0
Local nPedAbe  := 0
Local nValPed  := 0
Local dDtCad   := Date()
Local dUltCom  := Date()
Local dPriCom  := Date()
Local nAcul12m := 0
Local nAcumulo := 0
Local nCompras := 0
Local nCUltimo := 0
Local nTicket  := 0
Local lFeira   := .F.
Local lFeiraOk := .F.
Local cSequen := ""
Local cJsonGrav  := ""
Local cTxtSerasa := ""
Local oSerasa    := Nil
Local aAreaSim   := GetArea()
Local cChave     := ""
Local dDtUlt     := CtoD("")
Local cHrUlt     := ""
Default lSimula := .F.
Default cxFil := SC5->C5_FILIAL
Private cNumPed := SC5->C5_NUM

Conout('[Debug] - Iniciado GrvZZ5 Processo no pedido '+SC5->C5_FILIAL+SC5->C5_NUM )

_cUser := FwGetUserName(RetCodUsr())
If Upper(GetEnvServer())== "SCHEDULE" .And. Empty(_cUser)
	_cUser := "INTEGRADOR TOTVS"
EndIf

Conout('[IMPPEDMB][POLITICAS ZZ5] Gerando analise de pedido '+cPedido+ ' Filial '+cXFil)

dbSelectArea('SC5')
dbSetOrder(1)
If DbSeek(cxFil+cPedido)
	Conout('[ANALISE POLITICA] Avaliando Pedido '+cxFil+' '+cPedido)
Else
	Conout('[ANALISE POLITICA] - Pedido nao encontrado')
EndIf

dbSelectArea('SA1')
dbSetOrder(1)
dbSeek(xFilial('SA1')+SC5->C5_CLIENT+SC5->C5_LOJACLI)

nLcCli := SA1->A1_LC
dDtCad := SA1->A1_DTCAD

cQrySeq := "SELECT ISNULL(MAX(ZZ5_SEQUEN),'001') SEQUENCIA FROM ZZ5010 WITH (NOLOCK) WHERE ZZ5_FILIAL = '  ' AND ZZ5_PEDIDO = '"+SC5->C5_NUM+"' AND ZZ5_SEQUEN !='      ' AND D_E_L_E_T_ = ' '"
cAliasSeq := MpSysOpenQuery(cQrySeq) 
cSequen := Soma1( (cAliasSeq)->SEQUENCIA )
(cAliasSeq)->(dbCloseArea())

cQryFin := "SELECT "
cQryFin += "SUM(CASE WHEN E1_VENCREA < REPLACE(CONVERT(char(10), GETDATE(), 102), '.', '') THEN E1_SALDO+E1_SDACRES-E1_SDDECRE ELSE 0 END) VENCIDO, " 
cQryFin += "SUM(CASE WHEN E1_VENCREA >= REPLACE(CONVERT(char(10), GETDATE(), 102), '.', '') THEN E1_SALDO+E1_SDACRES-E1_SDDECRE ELSE 0 END) ABERTO "
cQryFin += "FROM SE1010 WITH (NOLOCK) WHERE E1_FILIAL  = '01' "
cQryFin += "AND E1_CLIENTE = '"+SC5->C5_CLIENT+"' AND E1_LOJA = '"+SC5->C5_LOJACLI+"' "
cQryFin += "AND E1_STATUS = 'A' "
cQryFin += "AND D_E_L_E_T_ = ' ' "
cAliasFin := MpSysOpenQuery(cQryFin) 
nTitAtr := (cAliasFin)->VENCIDO
nTitAber := (caliasFin)->ABERTO

//------------------ Analise Titulos Grupo -----------------------------
If !Empty(SA1->A1_GRPVEN)
	cQryFin := "SELECT "
	cQryFin += "SUM(CASE WHEN E1_VENCREA < REPLACE(CONVERT(char(10), GETDATE(), 102), '.', '') THEN E1_SALDO+E1_SDACRES-E1_SDDECRE ELSE 0 END) VENCIDO, " 
	cQryFin += "SUM(CASE WHEN E1_VENCREA >= REPLACE(CONVERT(char(10), GETDATE(), 102), '.', '') THEN E1_SALDO+E1_SDACRES-E1_SDDECRE ELSE 0 END) ABERTO "
	cQryFin += "FROM SE1010 SE1 WITH (NOLOCK), SA1010 SA1 WITH (NOLOCK) WHERE E1_FILIAL  = '01' "
	cQryFin += "AND E1_CLIENTE = A1_COD AND E1_LOJA = A1_LOJA "
	cQryFin += "AND E1_STATUS = 'A' "
	cQryFin += "AND A1_GRPVEN ='"+SA1->A1_GRPVEN+"' "
	cQryFin += "AND SE1.D_E_L_E_T_ = ' ' AND SA1.D_E_L_E_T_ = ' ' "
	cAliasFinG := MpSysOpenQuery(cQryFin) 
	nTitAtG := (cAliasFinG)->VENCIDO
	nTitAbG := (caliasFinG)->ABERTO
	(caliasFinG)->(dbCloseArea())
Else
	nTitAtG := 0
	nTitAbG := 0
EndIf
//-------------------------------------------------------------------------

cQryCli := "SELECT "
cQryCli += "MIN(F2_EMISSAO) PRICOM, MAX(F2_EMISSAO)ULTCOM, "
cQryCli += "COUNT(F2_DOC) COMPRAS, "
cQryCli += "COUNT(CASE WHEN F2_EMISSAO >= REPLACE(CONVERT(char(10), GETDATE()-365, 102), '.', '') THEN F2_DOC ELSE NULL END) CPULTANO, "

cQryCli += " SUM(CASE WHEN F2_EMISSAO >= REPLACE(CONVERT(char(10), GETDATE()-365, 102), '.', '') THEN F2_VALBRUT ELSE NULL END) VULTANO, "
cQryCli += " SUM(F2_VALBRUT ) VTOTAL, "

cQryCli += "AVG(CASE WHEN F2_EMISSAO >= REPLACE(CONVERT(char(10), GETDATE()-365, 102), '.', '') THEN F2_VALBRUT ELSE NULL END) TKTMED "
cQryCli += "FROM SF2010 WITH (NOLOCK) WHERE F2_FILIAL = '01' AND F2_TIPO = 'N' "
cQryCli += "AND F2_CLIENT = '"+SC5->C5_CLIENT+"' AND F2_LOJA ='"+SC5->C5_LOJACLI+"' AND SF2010.D_E_L_E_T_ = ' ' " 
cAliasCli := MpSysOpenQuery(cQryCli) 
dPriCom := stod((cAliasCli)->PRICOM)
dUltCom := stod((caliasCli)->ULTCOM)
nCompras := (cAliasCli)->VTOTAL
nCUltimo := (caliasCli)->VULTANO
nTicket  := (cAliasCli)->TKTMED

//--------------------------------------- ANALISE Ulima compra/valores grupo ------------------
If !Empty(SA1->A1_GRPVEN)
	cQryCli := "SELECT "
	cQryCli += "MIN(F2_EMISSAO) PRICOM, MAX(F2_EMISSAO)ULTCOM, "
	cQryCli += "COUNT(F2_DOC) COMPRAS, "
	cQryCli += "COUNT(CASE WHEN F2_EMISSAO >= REPLACE(CONVERT(char(10), GETDATE()-365, 102), '.', '') THEN F2_DOC ELSE NULL END) CPULTANO, "

	cQryCli += " SUM(CASE WHEN F2_EMISSAO >= REPLACE(CONVERT(char(10), GETDATE()-365, 102), '.', '') THEN F2_VALBRUT ELSE NULL END) VULTANO, "
	cQryCli += " SUM(F2_VALBRUT ) VTOTAL, "

	cQryCli += "AVG(CASE WHEN F2_EMISSAO >= REPLACE(CONVERT(char(10), GETDATE()-365, 102), '.', '') THEN F2_VALBRUT ELSE NULL END) TKTMED "
	cQryCli += "FROM SF2010 SF2 WITH (NOLOCK), SA1010 SA1 With (NOLOCK) WHERE F2_FILIAL >= '01' AND F2_TIPO = 'N' "
	cQryCli += "AND F2_CLIENT = A1_COD AND F2_LOJA = A1_LOJA AND SF2.D_E_L_E_T_ = ' ' AND SA1.D_E_L_E_T_ = ' ' " 
	cQryCli += "AND A1_GRPVEN = '"+SA1->A1_GRPVEN+"' " 
	cAliasCli := MpSysOpenQuery(cQryCli) 
	dPriComG := stod((cAliasCli)->PRICOM)
	dUltComG := stod((caliasCli)->ULTCOM)
	nCompraG := (cAliasCli)->VTOTAL
	nCUltimG := (caliasCli)->VULTANO
	nTicketG  := (cAliasCli)->TKTMED
	
Else
	dPriComG := stod('')
	dUltComG := stod('')
	nCompraG := 0
	nCUltimG := 0
	nTicketG := 0
EndIf

//---------------------------------------------------------------------------------------------

cQryPed := "SELECT "
cQryPed +="SUM(C5_XVLRBRU) VPEDIDOS, "
cQryPed +="COUNT(C5_NUM) PEDIDOS "
cQryPed +="FROM SC5010 WITH (NOLOCK) WHERE C5_FILIAL in('01','02') "
cQryPed +="AND C5_CLIENT = '"+SA1->A1_COD+"' AND C5_LOJACLI = '"+SA1->A1_LOJA+"' "
cQryPed +="AND C5_NUM !='"+cPedido+"' "
cQryPed +="AND D_E_L_E_T_ = ' ' AND C5_NOTA = '        ' "
Conout('[QUERY POLITICA MB 1] - '+cQryPed)
cAliasPed := MpSysOpenQuery(cQryPed) 
nPedAbe := (cAliasPed)->PEDIDOS
nValPed := (caliasPed)->VPEDIDOS

If !Empty(SA1->A1_GRPVEN)
	cQryPed := "SELECT "
	cQryPed +="SUM(C5_XVLRBRU) VPEDIDOS, "
	cQryPed +="COUNT(C5_NUM) PEDIDOS "
	cQryPed +="FROM SC5010 SC5 WITH (NOLOCK), SA1010 SA1 With (NOLOCK) WHERE C5_FILIAL in('01','02') AND A1_FILIAL = '  ' "
	cQryPed +="AND C5_CLIENT = A1_COD AND C5_LOJACLI = A1_LOJA "
	cQryPed +="AND C5_NUM !='"+cPedido+"' "
	cQryPed +="AND SC5.D_E_L_E_T_ = ' ' AND C5_NOTA = '        ' AND SA1.D_E_L_E_T_ = ' ' "
	cQryPed +=" AND A1_GRPVEN = '"+SA1->A1_GRPVEN+"' "
	Conout('[QUERY POLITICA MB 2] - '+cQryPed)
	cAliasPed := MpSysOpenQuery(cQryPed)

	nPedAbeg := (cAliasPed)->PEDIDOS
	nValPedg := (caliasPed)->VPEDIDOS
	
Else
	nPedAbeg := 0
	nValPedg := 0
EndIF

If !Empty(SA1->A1_GRPVEN)
	cQryLcGrp := "SELECT SUM(A1_LC) LCG FROM SA1010  WITH (NOLOCK)  WHERE A1_FILIAL = '  ' AND A1_GRPVEN = '"+SA1->A1_GRPVEN+"' AND D_E_L_E_T_ = ' ' "
	Conout('[QUERY POLITICA MB 3] - '+cQryLcGrp)
	cAliasLcG := MpSysOpenQuery(cQryLcGrp)
	nLcGrp := (cAliasLcG)->LCG
	(cAliasLcG)->(dbCloseArea())

	cQryLojas := "SELECT COUNT(A1_COD) LOJAS FROM SA1010 WITH (NOLOCK)  WHERE A1_FILIAL = '  ' AND A1_GRPVEN = '"+SA1->A1_GRPVEN+"' AND D_E_L_E_T_ = ' ' AND A1_MSBLQL !='1' "
	Conout('[QUERY POLITICA MB 4] - '+cQryLojas)
	cAliasLoj := MpSysOpenQuery(cQryLojas)
	nLojas := (cAliasLoj)->LOJAS
	Conout('Finalizada Query 4')
	(cAliasLoj)->(DBCLOSEAREA())

Else
	nLojas := 0
	nLcGrp := 0
EndIf

(cAliasFin)->(dbCloseArea())
(cAliasCli)->(dbCloseArea())
(cAliasPed)->(dbCloseArea())

//Executa consultas
If GetNewPar('MB_CREDSC5',.f.)
    Conout('Iniciando Analise de Credito.... '+SC5->C5_NUM)
	aRetCred := U_ANALISECRED(SC5->C5_NUM,.T.)
	Conout('Retorno Analise de Credito...... '+SC5->C5_NUM)
EndIf
Conout('Iniciando Analise Automatica   '+SC5->C5_NUM)
aAutoApv := VldApvauto(SC5->C5_FILIAL, SC5->C5_NUM)

Conout('Finalizando Analise Automatica '+SC5->C5_NUM)

If !lSimula
	Conout('Inicia ZZ5')
    RecLock('ZZ5',.T.)
    Replace ZZ5->ZZ5_USER With _cUser
    Replace ZZ5->ZZ5_FILIAL With SC5->C5_FILIAL
    Replace ZZ5->ZZ5_PEDIDO With SC5->C5_NUM
    Replace ZZ5->ZZ5_SEQUEN With cSequen
    Replace ZZ5->ZZ5_PEDAFV With SC5->C5_XPEDEMP
    Replace ZZ5->ZZ5_DTENTR With Date()
    Replace ZZ5->ZZ5_HRENTR With Time()
    Replace ZZ5->ZZ5_CLIENT With SA1->A1_COD+SA1->A1_LOJA
    Replace ZZ5->ZZ5_CLINOV With If(AllTrim(SA1->A1_XSITCLI)=="LEAD","S","N")
    Replace ZZ5->ZZ5_LCCLI With SA1->A1_LC
    Replace ZZ5->ZZ5_GRUPO With SA1->A1_GRPVEN
    Replace ZZ5->ZZ5_LOJASG With nLojas
    Replace ZZ5->ZZ5_TITABE With nTitAber
    Replace ZZ5->ZZ5_TITATR With nTitAtr
    Replace ZZ5->ZZ5_PEDABE With nValPed
    Replace ZZ5->ZZ5_DTCAD With SA1->A1_DTCAD
    Replace ZZ5->ZZ5_ACU12M With nCUltimo
    Replace ZZ5->ZZ5_ACUMUL With nCompras
    Replace ZZ5->ZZ5_TICKET With nTicket
    Replace ZZ5->ZZ5_SALDOL With SA1->A1_LC -(nTitAber + nTitAtr + nValPed + SC5->C5_XVLRBRU) 
    Replace ZZ5->ZZ5_ULTCOM With dUltCom
    If !Empty(dUltCom)
        Replace ZZ5->ZZ5_DIASUC With Date() - dUltCom
    EndIf
    Replace ZZ5->ZZ5_LCGRP With nLcGrp
    Replace ZZ5->ZZ5_TITABG With nTitAbG
    Replace ZZ5->ZZ5_TITATG With nTitAtG
    Replace ZZ5->ZZ5_PEDGRP With nValPedg
    Replace ZZ5->ZZ5_SLDLCG With nLcGrp - (nTitAbG+nTitAtG+nValPedG+SC5->C5_XVLRBRU)
    Replace ZZ5->ZZ5_UCOMGR With dUltComG

    If GetNewPar('MB_CREDSC5',.f.)
        //aRetCred := U_ANALISECRED(SC5->C5_NUM,.T.)
        Replace ZZ5->ZZ5_DTJOB With Date()
        Replace ZZ5->ZZ5_HRJOB With Time()
        Replace ZZ5->ZZ5_RETJOB With If(aRetCred[1],'S','N')
        Replace ZZ5->ZZ5_RETCON With aRetCred[2]
    EndIf
    //aAutoApv := VldApvauto(SC5->C5_FILIAL, SC5->C5_NUM)
    Replace ZZ5->ZZ5_VLDOBS With If(aAutoApv[3],'S','N')
    Replace ZZ5->ZZ5_VLDOC With If(aAutoApv[4],'S','N')
    Replace ZZ5->ZZ5_VLDTES With If(aAutoApv[5],'S','N')
    Replace ZZ5->ZZ5_ANALIS With aAutoApv[2]

    MsUnlock('ZZ5')
	Conout('Finaliza ZZ5')
    
	Conout('Gerando Registro ZB8')
	dbSelectArea('ZB8')
    RecLock('ZB8',.T.)
    Replace ZB8->ZB8_FILIAL With SC5->C5_FILIAL
    Replace ZB8->ZB8_NUM With SC5->C5_NUM
    Replace ZB8->ZB8_DATA With Date()
    Replace ZB8->ZB8_HORA With Time()
    Replace ZB8->ZB8_RESPONS With "INTEGRADOR"
    Replace ZB8->ZB8_MSG With "[Análise automática] " + aAutoApv[2]
    MsUnlock('ZB8')
	Conout('Finalizado Registro ZB8 ' +SC5->C5_NUM)

Else
    //Se for a simulação...
	/*aRetCred[2] += U_DEVSERFUN(SC5->C5_CLIENTE, SC5->C5_LOJACLI, "")
    cMsgApv := 'Análise Serasa: '+If(aRetCred[1],'Aprovado!','Reprovado!')+Chr(13)+Chr(10)+' Retorno análise Serasa:'+Chr(13)+Chr(10)+AretCred[2]+Chr(13)+Chr(10)+;
    Replicate('-',30)+Chr(13)+Chr(10)+;
    'Análise Politicas MB: '+If(aAutoApv[1],"Aprovado!","Reprovado!")+Chr(13)+Chr(10)+'Retorno análise interna:'+Chr(13)+Chr(10)+aAutoApv[2]+Chr(13)+Chr(10)+;
    'Status Envio: '+aAutoApv[8]
    VwSimula(cMsgApv)*/
    // Garante aRetCred mesmo se MB_CREDSC5 = .F.
    If !GetNewPar('MB_CREDSC5', .F.)
        // Roda análise de crédito interna mesmo na simulação
        aRetCred := U_ANALISECRED(SC5->C5_NUM, .T.)
    EndIf

    // Busca JSON gravado na ZBW (não consulta API)
    DbSelectArea("ZBW")
    ZBW->(DbSetOrder(1))
    cChave := xFilial("ZBW") + PadR(AllTrim(SC5->C5_CLIENT), 6) + PadR(AllTrim(SC5->C5_LOJACLI), 2)

    If ZBW->(DbSeek(cChave))
        While !ZBW->(Eof())                                       .And. ;
              AllTrim(ZBW->ZBW_FILIAL) == xFilial("ZBW")          .And. ;
              AllTrim(ZBW->ZBW_CLIENT) == AllTrim(SC5->C5_CLIENT) .And. ;
              AllTrim(ZBW->ZBW_LOJA)   == AllTrim(SC5->C5_LOJACLI)
            If !ZBW->(Deleted())
                dDtUlt    := ZBW->ZBW_DATA
                cHrUlt    := ZBW->ZBW_HORA
                cJsonGrav := ZBW->ZBW_JSON
            EndIf
            ZBW->(DbSkip())
        EndDo
    EndIf

    RestArea(aAreaSim)

    // Formata Serasa a partir do JSON gravado
    If Empty(cJsonGrav) .Or. Len(cJsonGrav) < 50
        cTxtSerasa := "Sem consulta Serasa gravada para este cliente." + CRLF + ;
                      "Realize uma consulta via F9 antes de usar o F8."
    ElseIf Left(AllTrim(cJsonGrav), 1) == "[" .Or. ;
           "[ERROR]" $ cJsonGrav              .Or. ;
           '"code":"5' $ cJsonGrav            .Or. ;
           '"code":"4' $ cJsonGrav
        cTxtSerasa := "Ultimo JSON Serasa gravado contem erro de API." + CRLF + ;
                      SubStr(cJsonGrav, 1, 150)
    Else
        oSerasa    := DevSerasa():New()
        cTxtSerasa := oSerasa:showTxtPME(cJsonGrav)
        FreeObj(oSerasa)
        If Empty(cTxtSerasa)
            cTxtSerasa := "Falha ao processar JSON Serasa gravado."
        EndIf
    EndIf

    // Monta mensagem — mesma estrutura do original
    cMsgApv := "Analise de Credito: " + IIf(aRetCred[1], "Aprovado!", "Reprovado!") + CRLF + ;
               "Retorno analise interna:" + CRLF + ;
               aRetCred[2] + CRLF + ;
               Replicate("-", 30) + CRLF + ;
               "Analise Serasa"
    If !Empty(dDtUlt)
        cMsgApv += " (gravada em " + DToC(dDtUlt) + " " + cHrUlt + ")"
    EndIf
    cMsgApv += ":" + CRLF + ;
               cTxtSerasa + CRLF + ;
               Replicate("-", 30) + CRLF + ;
               "Analise Politicas MB: " + IIf(aAutoApv[1], "Aprovado!", "Reprovado!") + CRLF + ;
               "Retorno analise politicas:" + CRLF + ;
               aAutoApv[2] + CRLF + ;
               "Status Envio: " + aAutoApv[8]

    VwSimula(cMsgApv)
EndIf

If GetNewPar('MB_CREDSC5',.f.) .And. !lSimula
	Conout('[Iniciando Tratamento no pedido] '+SC5->C5_NUM)
    RecLock('SC5',.f.)
	Replace SC5->C5_XAPVAUT With If(aRetCred[1] .and. aAutoApv[1],'S','N')
	Conout('[Final Politica MB] C5_XPAVAUTO = ' + SC5->C5_XAPVAUT)
	MsUnLock('SC5')

	If SC5->C5_XAPVAUT == 'S' //.And. SC5->C5_FILIAL =='01'
		/*If SC5->C5_XEST $ "SP/MS/MT" 
			
			dbSelectArea('ZB8')
			RecLock('ZB8',.T.)
			Replace ZB8->ZB8_FILIAL With xFilial('ZB8')
			Replace ZB8->ZB8_NUM With SC5->C5_NUM
			Replace ZB8->ZB8_DATA With Date()
			Replace ZB8->ZB8_HORA With Time()
			Replace ZB8->ZB8_RESPONS With "INTEGRADOR"
			Replace ZB8->ZB8_MSG With "[Análise automática] Pedido aprovado via sistema."
			MsUnlock('ZB8')
		
			RecLock('SC5',.F.)
			Replace SC5->C5_ZSTATUS With '60'
			Replace SC5->C5_ZMENSTA With 'APROVACAO AUTOMATICA!'
			MsUnlock('SC5')

		Else

			dbSelectArea('ZB8')
			RecLock('ZB8',.T.)
			Replace ZB8->ZB8_FILIAL With xFilial('ZB8')
			Replace ZB8->ZB8_NUM With SC5->C5_NUM
			Replace ZB8->ZB8_DATA With Date()
			Replace ZB8->ZB8_HORA With Time()
			Replace ZB8->ZB8_RESPONS With "INTEGRADOR"
			Replace ZB8->ZB8_MSG With "[Análise automática] Pedido apto para aprovação automática."
			MsUnlock('ZB8')
		EndIf
		*/
		
		dbSelectArea('ZB8')
		RecLock('ZB8',.T.)
		Replace ZB8->ZB8_FILIAL With xFilial('ZB8')
		Replace ZB8->ZB8_NUM With SC5->C5_NUM
		Replace ZB8->ZB8_DATA With Date()
		Replace ZB8->ZB8_HORA With Time()
		Replace ZB8->ZB8_RESPONS With "INTEGRADOR"
		Replace ZB8->ZB8_MSG With "[Análise automática] Pedido aprovado via sistema."
		MsUnlock('ZB8')
		
		RecLock('SC5',.F.)
		If GetNewPar("MV_XAPVAUT",.F.)
			Replace SC5->C5_ZSTATUS With '60'
			Replace SC5->C5_ZMENSTA With 'APROVACAO AUTOMATICA!'
		Else
			Replace SC5->C5_ZSTATUS With aAutoApv[8]
			Replace SC5->C5_ZMENSTA With 'Pedido Pronto para analise'
		EndIf
		MsUnlock('SC5')

	Else

        RecLock('SC5',.F.)
		Replace SC5->C5_ZSTATUS With aAutoApv[8]
		Replace SC5->C5_ZMENSTA With 'Bloqueado por analise automatica'
		MsUnlock('SC5')

	EndIf

	Conout('[Analise de Policita] Retorno Final: '+ SC5->C5_ZMENSTA)

EndIf

RestArea(aArea)

Return()

Static Function VldApvAuto(cFilPed,cPedido)

Local lApvAuto := .T.
Local cLog := ''
Local cqueryC6 := ""
Local cAliasC6 := ""
Local lObs := .T.
Local lOc := .T.
Local lTes := .T.
Local lEndEnt := .T.
Local lVend := .T.
Local cFlag := If(!aRetCred[1],'40','40')

If !(SC5->C5_XEST $  "SP/MS/MT" )
	cFlag := "40"
EndIf

/*If cFlag == '60' .And. SC5->C5_XEST $ "SP/MS/MT" 
	cFlag := '40'
EndIf*/

dbSelectArea('SC5')
dbSetOrder(1)
dbSeek(cFilPed+cPedido)

dbSelectArea('SA1')
dbSetOrder(1)
dbSeek(xFilial('SA1')+SC5->C5_CLIENT+SC5->C5_LOJACLI)

//Validando Vendedor Pedido X Vendedor Cliente
If SC5->C5_VEND1 != SA1->A1_VEND
	cLog += "|VENDEDOR DO PEDIDO DIFERE DO CLIENTE"
	lApvAuto := .F.
	lVend := .F.
    cFlag := "30"
EndIf

//Verifica se Pedido contem condição indefinida.
If SC5->C5_CONDPAG $ '00M/01M/45M/60M/98M/99M'
	cLog += "|CONDICAO DE PAGAMENTO NAO ENCONTRADA"
	lApvAuto := .F.
	lVend := .F.
    cFlag := "10"
EndIf

//Validando Itens com TES em branco
cQueryC6 := "SELECT COUNT(C6_PRODUTO) ITENS FROM SC6010 SC6 WITH (NOLOCK) WHERE C6_FILIAL = '"+cFilPed+"' AND C6_NUM = '"+cPedido+"' AND C6_TES = 'XYZ' AND D_E_L_E_T_= ' ' "
cAliasC6 := MpSysOpenQuery(cQueryC6) 
If !(cAliasC6)->(Eof())
	If (cAliasC6)->ITENS > 0
		cLog +="|ITEM(S) SEM TES"
		lAptAuto := .F.
		lTes := .F.
        cFlag := "10"
	EndIf
EndIf
(cAliasC6)->(DbCloseArea())

//Validando Pedido com Observação
If !Empty(SC5->C5_ZZOBPED) .Or. !Empty(SC5->C5_ZZOBEXP) .Or. !Empty(SC5->C5_XOBSINT)
	cLog += "|PEDIDO COM OBSERVACAO"
	lApvAuto := .f.
	lObs := .F.
    cFlag := "10"
EndIf

//Validando Clinte com ordem de compra obrigatório
If Empty(SC5->C5_MENNOTA) .AND. SA1->A1_XPREDIO =="S"
	cLog +="|FALTANDO ORDEM DE COMPRA"
	lAptAuto := .F.
	lOc := .F.
    cFlag := "10"
EndIf

//Validando Endereço de entrega
If !Empty(SA1->A1_ENDENT)
	cLog += "|VALIDAR ENDEREÇO DE ENTREGA"
	lApvAuto := .F.
	lEndEnt := .F.
    cFlag := "10"
EndIf

If AllTrim(SA1->A1_XSITCLI)=="LEAD"
    cLog += "|CLIENTE LEAD"
	lApvAuto := .F.
	lLead := .T.
    cFlag := "10"
EndIf

Return({lApvAuto, cLog, lObs, lOc, lTes, lEndEnt, lVend, cFlag })

Static Function VwSimula(cMsgApv)

Local oGroup1
Local oGroup2
Local oMultiGe1
Local cMultiGe1 := cMsgApv
Local oSay1
Static oDlg

  DEFINE MSDIALOG oDlg TITLE "Simulação Aprovação Pedido MB" FROM 000, 000  TO 700, 850 COLORS 0, 16777215 PIXEL

    @ 000, 000 GROUP oGroup1 TO 032, 424 PROMPT "Pedido" OF oDlg COLOR 0, 16777215 PIXEL
    @ 010, 003 SAY oSay1 PROMPT "Pedido: "+SC5->C5_NUM+" Analise em "+Dtoc(Date())+" "+Time() SIZE 319, 007 OF oDlg COLORS 0, 16777215 PIXEL
    @ 033, 001 GROUP oGroup2 TO 348, 423 PROMPT "Resumo Analise" OF oDlg COLOR 0, 16777215 PIXEL
    @ 040, 002 GET oMultiGe1 VAR cMultiGe1 OF oDlg MULTILINE SIZE 419, 305 COLORS 0, 16777215 READONLY HSCROLL PIXEL

  ACTIVATE MSDIALOG oDlg CENTERED

Return()


User Function SmlApv()

    Local cPedido := SC5->C5_NUM
    Local lSimula := .T.
    FWMsgRun(, {|| U_GrvZZ5(cPedido,lSimula) }, "Processando", "Simulando Análise de Pedido MB" )

Return()


User Function TstApv()

Local cPedido := ""
Local lSimula := .T.

MsgRun("Preparando Ambiente","Teste de Aprovação" , { || RPCSetEnv( '01', '01', ,,,, {}) } ) 
dbSelectArea('SC5')
dbSetOrder(1)
dbSeek(xFilial('SC5')+'187036')
FWMsgRun(, {|| U_GrvZZ5(cPedido,lSimula) }, "Processando", "Simulando Análise de Pedido MB" )

Return()
