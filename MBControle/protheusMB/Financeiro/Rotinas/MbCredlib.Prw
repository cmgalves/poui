#INCLUDE "Totvs.ch"

/*/
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
±±ÉÍÍÍÍÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍËÍÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍËÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍÍÍÍ»±±
±±ºPrograma  ³ISCREDLIB º Autor ³ Wheber bogdanaviciusºData ³  09/03/11   º±±
±±ÌÍÍÍÍÍÍÍÍÍÍØÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍ¹±±
±±ºDescricao ³ Biblioteca com Funcoes para Analise de Credito             º±±
±±º          ³                                                            º±±
±±ÌÍÍÍÍÍÍÍÍÍÍØÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¹±±
±±ºUso       ³ Analise de Credito                                         º±±
±±ÈÍÍÍÍÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¼±±
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
ßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßß
/*/

User Function CREDALT(_cCli,_cLoja,_nLc,_cMotivo)

Local _nLcAlt := 0
Private aArea := GetArea()

dbSelectArea('SA1')
dbSetOrder(1)
SA1->(dbSeek(xFilial('SA1')+_cCli+_cLoja))


_cNumAlt := GetSx8Num("SZ8","Z8_ALTERAC")
ConfirmSx8() 

_nLcAlt :=LcRound(_nLc)

DbSelectArea('SZ8')
RecLock('SZ8',.T.)
Replace SZ8->Z8_FILIAL With xFilial('SZ8')
Replace SZ8->Z8_CLIENTE With _cCli
Replace SZ8->Z8_LOJA With _cLoja
Replace SZ8->Z8_ALTERAC With _cNumAlt
Replace SZ8->Z8_LCANT With SA1->A1_LC
Replace SZ8->Z8_LCALT With _nLcAlt
Replace SZ8->Z8_USER With SubStr(cUsuario,7,15)
Replace SZ8->Z8_MOTIVO With Upper(_cMotivo)
Replace SZ8->Z8_DATA With Date()
Replace SZ8->Z8_HORA With Time()
MsUnLock('SZ8')

RecLock('SA1',.F.)
Replace SA1->A1_LC With _nLcAlt
MsUnLock('SA1')
RestArea(aArea)
Return()  

Static Function LcRound(_nVal)

Private _nStep := 100
Private _nRet := 0

If Int( (_nVal/_nStep) ) != (_nVal/_nStep)
	_nRet := (  Int( _nVal / _nStep)  * _nStep ) + _nStep
Else
	_nRet := _nVal
Endif

Return(_nRet)     

User Function IsCrdPed(_cCliente,_cLoja,_nTipo)


/***********************************************************************|
| _nTipo                                                                |
| 1 - Retorna Apenas Valor de Pedidos em Aberto.                        |
| 2- Retorna um Vetor com os Pedidos em Aberto, e o Valor de cada um.   |
************************************************************************/

Private _nPed := 0
Private _aPeds := {}
Private _cQuery := ""                   
Private aArea := GetArea()

If _nTipo == 1
	
	_cQuery += "SELECT SUM(L1_VLRLIQ*2)PEDIDOS FROM "
	_cQuery += RetSqlName('SL1')+" SL1 "
	_cQuery += "WHERE L1_FILIAL IN('01','02','03','30','31','95','97','93','94') "
	_cQuery += "AND L1_CLIENTE = '"+_cCliente+"' "
	_cQuery += "AND L1_LOJA ='"+_cLoja+"' "
	_cQuery += "AND L1_SERIE = '   ' "
	_cQuery += "AND L1_FLAG !='9' "
	_cQuery += "AND L1_EMISSAO >= '" + Dtos( ( dDataBase - 730) ) + "'"
	_cQuery += "AND L1_DOC = '      ' "
	_cQuery += "AND L1_TIPO != 'V' "
	_cQuery += "AND L1_NROPCLI NOT LIKE '*%' "
	_cQuery += "AND SL1.D_E_L_E_T_ = ' ' "
	dbUseArea(.T.,"TOPCONN",TcGenQry(,,_cQuery),"TRB",.T.,.T.)
	_nPed := If(!TRB->(Eof()),TRB->PEDIDOS,0)
	TRB->(dbCloseArea())
	RestArea(aArea)
	
	Return(_nPed)  
	
ElseIf _nTipo ==2
    
    _cQuery += "SELECT L1_FILIAL FILIAL,L1_NUM NUM, L1_UDTORIG DATAORI,L1_USUARIO USUARIO, L1_COMPUT COMPUT, L1_VLRLIQ*2 VALOR "
	_cquery += "FROM "+RetSqlName('SL1')+" SL1 "
	_cQuery += "WHERE L1_FILIAL IN('01','02','03','30','31','95','97','93','94') "
	_cQuery += "AND L1_CLIENTE = '"+_cCliente+"' AND L1_LOJA = '"+_cLoja+"' "
	_cQuery += "AND L1_FLAG !='9' "
	_cQuery += "AND L1_SERIE = '   ' AND L1_DOC ='      ' AND L1_TIPO != 'V' "
	_cQuery += "AND L1_NROPCLI NOT LIKE '*CANC%' "
	_cQuery += "AND SL1.D_E_L_E_T_ = ' ' "
	dbUseArea(.T.,"TOPCONN",TcGenQry(,,_cQuery),"TRB",.T.,.T.)
	dbSelectArea('TRB')
	DbGoTop()
	While !TRB->(Eof())
		aAdd(_aPeds,{FILIAL, NUM, DATAORI, USUARIO, COMPUT, VALOR})
		TRB->(DbSkip())
	EndDo              
	TRB->(dbCloseArea())
	RestArea(aArea)
	
	Return(_aPeds)
	
EndIf

Return()

User Function RetSalCred(_cCliente,_cLoja)

	Private _nSalCred := 0             
	Private _nSalTit := 0
	Private aArea := Getarea()
		
	dbSelectArea('SA1')
	dbSetOrder(1)
	dbSeek(xFilial('SA1')+_cCliente+_cLoja) 

	_nPed := U_IsCrdPed(SA1->A1_COD,SA1->A1_LOJA,1)

	_nSalCred := SA1->A1_LC - SA1->A1_SALDUP - _nPed 
	
	_nSalTit := SaldoTit(SA1->A1_COD,SA1->A1_LOJA)
		
	RestArea(aArea) 
	
Return({SA1->A1_LC, _nSaltit, _nPed })	              


User Function mAtrazo(cCliente,cLoja,nMeses)

Local nAtrazo := 0
Local cQuery := ""
Local aArea := GetArea()
Local nAtrazo := 0
Default nMeses := 12

cQuery += "SELECT E1_PREFIXO,E1_NUM,E1_PARCELA,E1_VENCREA VENCTO ,E5_DATA DATAE5 "
cQuery += "FROM SE1010 SE1, SA1010 SA1, SE5010 SE5 "
cQuery += "WHERE SA1.A1_FILIAL = '  ' "
cQuery += "AND SA1.A1_COD = '"+cCliente+"' AND SA1.A1_LOJA = '"+cLoja+"' "
cQuery += "AND SE1.E1_FILIAL >= '01' "
cQuery += "AND SE1.E1_CLIENTE = SA1.A1_COD "
cQuery += "AND SE1.E1_LOJA = SA1.A1_LOJA "
cQuery += "AND SE1.E1_EMISSAO >= '"+Dtos(Date()-(30*nMeses))+"' "
cQuery += "AND SE5.E5_DATA > SE1.E1_VENCREA "
cQuery += "AND SE1.E1_FATURA IN ('      ', 'NOTFAT') "
cQuery += "AND SE5.E5_TIPODOC IN('VL','BA','V2','CP','LJ','R$') "
cQuery += "AND SE1.E1_PREFIXO >= '   ' "
cQuery += "AND SE1.E1_PREFIXO <= 'ZZZ' "
cQuery += "AND SE1.E1_TIPO NOT LIKE '__-' "
cQuery += "AND SE1.E1_TIPO NOT IN ('RA ', 'PA ', 'NCC', 'NDF','NCE') "
cQuery += "AND SA1.D_E_L_E_T_ <> '*' "
cQuery += "AND SE1.D_E_L_E_T_ <> '*' "
cQuery += "AND SE5.E5_FILIAL = '  ' "
cQuery += "AND SE5.E5_NATUREZ = SE1.E1_NATUREZ "
cQuery += "AND SE5.E5_PREFIXO = SE1.E1_PREFIXO "
cQuery += "AND SE5.E5_NUMERO = SE1.E1_NUM "
cQuery += "AND SE5.E5_PARCELA = SE1.E1_PARCELA "
cQuery += "AND SE5.E5_TIPO = SE1.E1_TIPO "
cQuery += "AND SE5.E5_CLIFOR = SE1.E1_CLIENTE "
cQuery += "AND SE5.E5_LOJA = SE1.E1_LOJA "
cQuery += "AND SE5.E5_MOTBX <> 'LIQ' "
cQuery += "AND SE5.E5_SITUACA <> 'C' "
cQuery += "AND SE5.D_E_L_E_T_ <> '*' "
cQuery += "AND NOT EXISTS (SELECT A.E5_NUMERO "
cQuery += "                       FROM SE5010 A "
cQuery += "                       WHERE A.E5_FILIAL = '  ' "
cQuery += "                       AND A.E5_NATUREZ = SE5.E5_NATUREZ "
cQuery += "                       AND A.E5_PREFIXO = SE5.E5_PREFIXO "
cQuery += "                       AND A.E5_NUMERO = SE5.E5_NUMERO "
cQuery += "                       AND A.E5_PARCELA = SE5.E5_PARCELA "
cQuery += "                       AND A.E5_TIPO = SE5.E5_TIPO "
cQuery += "                       AND A.E5_CLIFOR = SE5.E5_CLIFOR "
cQuery += "                       AND A.E5_LOJA = SE5.E5_LOJA "
cQuery += "                       AND A.E5_SEQ = SE5.E5_SEQ "
cQuery += "                       AND A.E5_TIPODOC = 'ES' "
cQuery += "                       AND A.E5_RECPAG <> 'R' "
cQuery += "                       AND A.D_E_L_E_T_ <> '*') "
cQuery += " ORDER BY SE5.R_E_C_N_O_ "
 
dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),"TRA",.T.,.T.)   
	
	TcSetField("TRA","VENCTO","D",8,0)
	TcSetField("TRA","DATAE5","D",8,0)
                                                         
	While !TRA->(Eof())
	    If ( DATAE5 > VENCTO ) .And. (DATAE5 - VENCTO) > nAtrazo
	    	nAtrazo := (DATAE5 - VENCTO)
	    EndIf
		TRA->(DbSkip())
	EndDo           
	
	TRA->(dbCloseArea())                                                                           
	
	RestArea(aArea)

Return(nAtrazo)                      

User Function titCli(_cCliente,_cLoja)

Local aArea := GetArea()
Local cQuery := ""
Local lAberto := .F.
Local lAtraso := .F.

cQuery := "SELECT "
cQuery += "COUNT( CASE WHEN SE1.E1_VENCREA >= '"+Dtos(Date())+"' THEN 1 ELSE NULL END) ABERTOS, "
cQuery += "COUNT( CASE WHEN SE1.E1_VENCREA < '"+Dtos(Date())+"' THEN 1 ELSE NULL END) ATRASADOS "
cQuery += "FROM "+RetSqlName('SE1')+" SE1 "
cQuery += "WHERE E1_FILIAL = '"+xFilial('SE1')+"' "
cQuery += "AND E1_CLIENTE = '"+_cCliente+"' AND E1_LOJA = '"+_cLoja+"' "
cQuery += "AND E1_TIPO NOT IN ('NCC','RA ','OP ','NCE')
cQuery += "AND E1_SALDO > 15 "
cQuery += "AND SE1.D_E_L_E_T_ = ' ' "  
dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),"TRD",.T.,.T.)   
If !TRD->(Eof())
	 lAberto := If(TRD->ABERTOS > 0, .T., .F.)
	 lAtraso := If(TRD->ATRASADOS > 0, .T., .F.)
EndIf
TRD->(dbCloseArea())
RestArea(aArea)
Return( {lAberto , lAtraso} )

Static Function SaldoTit(cCliente,cLoja)
Local _nSaldo := 0
Local cQuery := ""                                          
Local aArea := GetArea()

cQuery += " SELECT E1_LOJA, "
cQuery += "        E1_PREFIXO,"
cQuery += "        E1_NUM,"
cQuery += "        E1_PARCELA,"
cQuery += "        E1_TIPO,"
cQuery += "        E1_EMISSAO, E1_ACRESC, " 
cQuery += "        E1_VALOR,"
cQuery += "		E1_VENCREA,"
cQuery += "		(E1_SDACRES + E1_SALDO - E1_SDDECRE) SALDO, "
cQuery += "        X5_DESCRI,"
cQuery += "        SE1.R_E_C_N_O_ SE1RECNO,"
cQuery += "        SX5.X5_DESCRI"
cQuery += "   FROM SE1010 SE1, SA1010 SA1, SX5010 SX5"
cQuery += "   WHERE A1_COD = '"+cCliente+"' "
cQuery += "   AND A1_LOJA = '"+cLoja+ "' "
cQuery += "    AND A1_FILIAL = '  ' "
cQuery += "    AND E1_CLIENTE = A1_COD "
cQuery += "    AND E1_LOJA = A1_LOJA "
cQuery += "    AND E1_FILIAL = '  ' "
cQuery += "    AND E1_TIPO NOT IN ('NCC', 'RA ','NCE') "
cQuery += "    AND E1_PREFIXO >= '   ' "
cQuery += "    AND E1_PREFIXO <= 'ZZZ' "
cQuery += "    AND E1_SALDO > 0 "
cQuery += "    AND E1_FATURA IN ('      ', 'NOTFAT') "
cQuery += "    AND SA1.D_E_L_E_T_ <> '*' "
cQuery += "    AND SE1.D_E_L_E_T_ <> '*' "
cQuery += "    AND X5_TABELA = '07' "
cQuery += "    AND X5_CHAVE = E1_SITUACA "
cQuery += "    AND X5_FILIAL = '  ' "
cQuery += "    AND SX5.D_E_L_E_T_ <> '*' "
cQuery += "    AND SE1.E1_TIPO NOT LIKE '__-' "
cQuery += " UNION ALL "
cQuery += " SELECT E1_LOJA, "
cQuery += "        E1_PREFIXO, "
cQuery += "        E1_NUM, "
cQuery += "        E1_PARCELA, "
cQuery += "        E1_TIPO, "
cQuery += "        E1_EMISSAO, "
cQuery += "        E1_VALOR, E1_ACRESC, "
cQuery += "		E1_VENCREA, "
cQuery += "		(E1_SDACRES + E1_SALDO - E1_SDDECRE) SALDO, "
cQuery += "        X5_DESCRI, "
cQuery += "        SE1.R_E_C_N_O_ SE1RECNO, "
cQuery += "        SX5.X5_DESCRI "
cQuery += "   FROM SE1010 SE1, SA1010 SA1, SX5010 SX5 "
cQuery += "  WHERE A1_COD = '"+cCliente+"' "
cQuery += "	AND A1_LOJA = '"+cLoja+"' "
cQuery += "    AND A1_FILIAL = '  ' "
cQuery += "    AND E1_CLIENTE = A1_COD "
cQuery += "    AND E1_LOJA = A1_LOJA "
cQuery += "    AND E1_FILIAL = '  ' "
cQuery += "    AND E1_TIPO NOT IN ('NCC', 'RA ','NCE') "
cQuery += "    AND E1_PREFIXO >= '   ' "
cQuery += "    AND E1_PREFIXO <= 'ZZZ' "
cQuery += "    AND E1_SALDO > 0 "
cQuery += "    AND E1_FATURA IN ('      ', 'NOTFAT') "
cQuery += "    AND SA1.D_E_L_E_T_ <> '*' "
cQuery += "    AND SE1.D_E_L_E_T_ <> '*' "
cQuery += "    AND X5_TABELA = '07' "
cQuery += "    AND X5_CHAVE = E1_SITUACA "
cQuery += "    AND X5_FILIAL = '  ' "
cQuery += "    AND SX5.D_E_L_E_T_ <> '*' "
cQuery += "    AND SE1.E1_TIPO LIKE '__-' "
//cQuery += "  ORDER BY SE1RECNO "
cQuery += " UNION ALL "
cQuery += "  SELECT E1_LOJA, "
cQuery += "       E1_PREFIXO, "
cQuery += "        E1_NUM, "
cQuery += "        E1_PARCELA, "
cQuery += "        E1_TIPO, "
cQuery += "        E1_EMISSAO, "
cQuery += "        E1_VALOR, E1_ACRESC, "
cQuery += "    E1_VENCREA, "
cQuery += "    (E1_VALOR ) SALDO, "
cQuery += "        X5_DESCRI, "
cQuery += "        SE1.R_E_C_N_O_ SE1RECNO, "
cQuery += "        SX5.X5_DESCRI "
cQuery += "   FROM SE1010 SE1, SA1010 SA1, SX5010 SX5 "
cQuery += "  WHERE A1_COD = '"+cCliente+"' "
cQuery += "  AND A1_LOJA = '"+cLoja+"' "
cQuery += "    AND A1_FILIAL = '  ' "
cQuery += "    AND E1_CLIENTE = A1_COD "
cQuery += "    AND E1_LOJA = A1_LOJA "
cQuery += "    AND E1_FILIAL = '  ' "
cQuery += "    AND E1_TIPO = 'CH ' "
cQuery += "    AND E1_PREFIXO >= '   ' "
cQuery += "    AND E1_PREFIXO <= 'ZZZ' "
cQuery += "    AND E1_SALDO = 0 "
cQuery += "    AND E1_VENCREA > '"+Dtos(Date())+"' "
cQuery += "    AND E1_FATURA IN ('      ', 'NOTFAT') "
cQuery += "    AND SA1.D_E_L_E_T_ <> '*' "
cQuery += "    AND SE1.D_E_L_E_T_ <> '*' "
cQuery += "    AND X5_TABELA = '07' "
cQuery += "    AND X5_CHAVE = E1_SITUACA "
cQuery += "    AND X5_FILIAL = '  ' "
cQuery += "    AND SX5.D_E_L_E_T_ <> '*' "
cQuery += "    AND SE1.E1_TIPO NOT LIKE '__-' "
cQuery += "  ORDER BY SE1RECNO"     
dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),"TRA",.T.,.T.)   
TcSetField("TRA","E1_EMISSAO","D",8,0)
While !TRA->(Eof())
	_nSaldo += If(E1_EMISSAO == dDataBase,( (TRA->E1_VALOR*2)+TRA->E1_ACRESC),TRA->SALDO) 
	TRA->(dbSkip())
EndDo
TRA->(dbCloseArea())
RestArea(aArea)
Return(_nSaldo)

User Function RetAtraso(cCliente)

Local cAlias    := GetNextAlias()
Local cQuery    := ""
Local nDiasAnl  := GetNewPar('MV_NDIASAN', 365)
Local nAtraso   := GetNewPar('MV_NATSANL' , 5  )
Local nMedia    := 0
Local nTitulos  := 0
Local aArea     := GetArea()

cQuery := "SELECT "
cQuery += " NVL(COUNT(CASE WHEN TO_DATE(DATAE5,'YYYYMMDD')-TO_DATE(VENCTO,'YYYYMMDD') > "+AllTrim(Str(nAtraso))+" THEN 1 ELSE NULL END ),0)TITULOS, " 
cQuery += " ROUND(NVL(AVG(TO_DATE(DATAE5,'YYYYMMDD')-TO_DATE(VENCTO,'YYYYMMDD')),0),0)MEDIA "
cQuery += " FROM ( "
cQuery += " SELECT E1_CLIENTE, E1_LOJA,A1_NOME, E1_PREFIXO,E1_NUM,E1_PARCELA,E1_VENCREA VENCTO ,E5_DATA DATAE5 , "
cQuery += " TO_DATE(E1_VENCREA,'YYYYMMDD'), TO_DATE(E5_DATA,'YYYYMMDD'), "
cQuery += " TO_DATE(E5_DATA,'YYYYMMDD')-TO_DATE(E1_VENCREA,'YYYYMMDD') DIAS "
cQuery += " FROM SE1010 SE1, SA1010 SA1, SE5010 SE5 "
cQuery += " WHERE SA1.A1_FILIAL = '  ' " 
cQuery += " AND SE1.E1_FILIAL >= '01' "
cQuery += " AND SE1.E1_CLIENTE = SA1.A1_COD " 
cQuery += " AND SE1.E1_LOJA = SA1.A1_LOJA "
cQuery += " AND SE1.E1_EMISSAO >= '"+dtos(Date()-nDiasAnl)+"' "
cQuery += " AND SE5.E5_DATA > SE1.E1_VENCREA "
cQuery += " AND SE1.E1_FATURA IN ('      ', 'NOTFAT') "
cQuery += " AND SE5.E5_TIPODOC IN('VL','BA','V2','CP','LJ','R$') "
cQuery += " AND SE1.E1_PREFIXO >= '   ' "
cQuery += " AND SE1.E1_PREFIXO <= 'ZZZ' "
cQuery += " AND SE1.E1_TIPO NOT LIKE '__-' "
cQuery += " AND E1_VENCREA >='"+dtos(Date()-nDiasAnl)+"' AND E5_DATA >='"+dtos(Date()-nDiasAnl)+"' "
cQuery += " AND SE1.E1_TIPO IN('BO','BOL') "
cQuery += " AND SE1.E1_TIPO NOT IN ('RA ', 'PA ', 'NCC', 'NDF','NCE') "
cQuery += " AND SA1.D_E_L_E_T_ <> '*' "
cQuery += " AND SE1.D_E_L_E_T_ <> '*' "
cQuery += " AND SE5.E5_FILIAL = '  ' "
cQuery += " AND SA1.A1_ULTCOM >='"+dtos(Date()-nDiasAnl)+"' "
cQuery += " AND A1_COD = '"+cCliente+"' "
cQuery += " AND SE5.E5_NATUREZ = SE1.E1_NATUREZ "
cQuery += " AND SE5.E5_PREFIXO = SE1.E1_PREFIXO "
cQuery += " AND SE5.E5_NUMERO = SE1.E1_NUM "
cQuery += " AND SE5.E5_PARCELA = SE1.E1_PARCELA "
cQuery += " AND SE5.E5_TIPO = SE1.E1_TIPO "
cQuery += " AND SE5.E5_CLIFOR = SE1.E1_CLIENTE "
cQuery += " AND SE5.E5_LOJA = SE1.E1_LOJA "
cQuery += " AND SE5.E5_MOTBX <> 'LIQ' "
cQuery += " AND SE5.E5_SITUACA <> 'C' "
cQuery += " AND SE5.D_E_L_E_T_ <> '*' "
cQuery += " AND NOT EXISTS (SELECT A.E5_NUMERO "
cQuery += "                        FROM SE5010 A "
cQuery += "                        WHERE A.E5_FILIAL = '  ' "
cQuery += "                        AND A.E5_NATUREZ = SE5.E5_NATUREZ "
cQuery += "                        AND A.E5_PREFIXO = SE5.E5_PREFIXO "
cQuery += "                        AND A.E5_NUMERO = SE5.E5_NUMERO "
cQuery += "                        AND A.E5_PARCELA = SE5.E5_PARCELA "
cQuery += "                        AND A.E5_TIPO = SE5.E5_TIPO "
cQuery += "                       AND A.E5_CLIFOR = SE5.E5_CLIFOR "
cQuery += "                       AND A.E5_LOJA = SE5.E5_LOJA "
cQuery += "                       AND A.E5_SEQ = SE5.E5_SEQ "
cQuery += "                       AND A.E5_TIPODOC = 'ES' "
cQuery += "                       AND A.E5_RECPAG <> 'R' "
cQuery += "AND A.D_E_L_E_T_ <> '*') "
cQuery += "ORDER BY SE5.R_E_C_N_O_ )"
dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAlias,.T.,.T.)  
nTitulos := (calias)->TITULOS
nMedia   := (cAlias)->MEDIA
(cAlias)->(dbCloSeArea())
RestArea(aArea)

Return({nTitulos, nMedia})

User Function TstAtraso()

MsgRun("Preparando Ambiente","CREDLIB" , { || RPCSetEnv( '01', '01', ,,,, {}) } )
//aInfo := U_RetAtraso('111901')
//MsgInfo('Teste')

nAtraso := U_mAtrazo('029254','01')

Return()
