//#INCLUDE "XMLXFUN.CH"
#Include "RWMAKE.CH"
#Include "PROTHEUS.CH"
#include "topconn.ch"
#include "tbiconn.ch"

User function MbGrn001()

	nOpcao := Aviso("Seleção de Integrador", "Selecione a Informação que deseja trabalhar:", { "Pedidos", "Clientes" }, 1)

	If nOpcao == 1
		Private aRotina :={}
		Private _aPergs := {}
		Private _aRet
		aCores := {	{'ZB5->ZB5_IMPORT=="0" ','BR_AMARELO' },;
			{'ZB5->ZB5_IMPORT=="2" ','CHECKED' },;	//Pedido de Venda liberado
			{'ZB5->ZB5_IMPORT=="9" ','BR_CINZA' },;	//Pedido de Venda liberado
			{'ZB5->ZB5_IMPORT=="C" ','BR_PRETO' },;	//Pedido de Venda liberado
		    {'ZB5->ZB5_IMPORT=="1" ','BR_VERMELHO' }}	//Pedido de Venda liberado

		//P=Pendente;A=Aprovada;R=Reprovada

		Default cCli := ''
		Default clj  := ''

		cFiltro := ''

		aAdd(_aPergs,{2,"Status Pedido",1,{"Todos","0-Não Importados","2-Importados","C-Pendente Cadastro"},60,,.F.})
		aAdd(_aPergs,{1,"Recebimento De"  ,Date(),"","","","",50,.F.}) // Tipo data
		aAdd(_aPergs,{1,"Recebimento Até"  ,Date(),"","","","",50,.F.}) // Tipo data

		If ParamBox(_aPergs ,"Filtros para abertura",@_aRet,,,,,,,,.T.,.T.)
			//cFiltro := ''
			cFiltro += " ZB5_DTIMP >='"+Dtos(_aRet[2])+"' AND ZB5_DTIMP <='"+Dtos(_aRet[3])+"' "
			If ValType(_aRet[1])=="C"
				cFiltro += If(!Empty(cFiltro)," AND ","")+ " ZB5_IMPORT ='"+SubStr(_aRet[1],1,1)+"' "
			EndIf
		else
			Return()
		EndIf
		aButton := {}
		cCadastro := 'Painel de Pedidos MB - Guarani X ERP'
		aRotina := { { "Pesquisar"           ,  "AxPesqui"           , 0 , 1   },;
			{ "Visualizar Ped. Guarani"  ,  "U_VerPvGrn()"  , 0 , 2   },;
			{ "Visualizar Ped. Totvs" ,  "U_VerPvPrt()"  , 0 , 3   },;
			{ "Reimporta Pedido" ,  "U_ReimpMb()"  , 0 , 3   },;
			{ "Documentos"               ,  "MsDocument"    , 0 , 4,  }}

		mBrowse( 6, 1,22,75,"ZB5",,,,,,aCores,,,,,,,,cFiltro)

	Else

		Private aRotina :={}
		Private _aPergs := {}
		Private _aRet
		aCores := {	{'ZA1->ZA1_STATUS=="0" ','BR_AMARELO' },;
			{'ZA1->ZA1_STATUS=="1" ','BR_VERDE' },;	//Pedido de Venda liberado
		{'ZA1->ZA1_STATUS=="2" ','BR_CINZA' }}	//Pedido de Venda liberado

		//P=Pendente;A=Aprovada;R=Reprovada

		Default cCli := ''
		Default clj  := ''

		cFiltro := ''

		aAdd(_aPergs,{2,"Status Clientes",1,{"Todos","0-Não Importados","1-Importados",},60,,.F.})
		aAdd(_aPergs,{1,"Recebimento De"  ,Date(),"","","","",50,.F.}) // Tipo data
		aAdd(_aPergs,{1,"Recebimento Até"  ,Date(),"","","","",50,.F.}) // Tipo data

		If ParamBox(_aPergs ,"Filtros para abertura",@_aRet,,,,,,,,.T.,.T.)
			cFiltro := ''
		else
			Return()
		EndIf

		cCadastro := 'Painel de Clientes MB - Guarani X ERP'
		aRotina := { { "Pesquisar"           ,  "AxPesqui"           , 0 , 1   },;
			{ "Visualizar Cliente Guarani"  ,  "U_VerClGrn()"  , 0 , 2   },;
			{ "Visualizar Cliente Totvs" ,  "U_VerClPrt()"  , 0 , 3   },;
			{ "Documentos"               ,  "MsDocument"    , 0 , 4,  }}

		mBrowse( 6, 1,22,75,"ZA1",,,,,,aCores,,,,,,,,cFiltro)

	EndIf

Return()

User Function ImpCliMb()

	MsgRun("Preparando Ambiente","Importação de Clientes MB." , { || RPCSetEnv( '01', '01', ,,,, {}) } )

	ArqTrab('clientes')

	dbSelectArea("CLIENTEIMP")
	dbSelectArea('ZA1')
	While !CLIENTEIMP->(Eof())
		Conout('[INTCLIMB] Criando Novo Registro ZA1 - '+CLIENTEIMP->CODGUARANI )
		RecLock('ZA1',.T.)
		Replace ZA1->ZA1_FILIAL With xFilial('ZA1')
		Replace ZA1->ZA1_CODGRN With CLIENTEIMP->CODGUARANI
		Replace ZA1->ZA1_NOME With CLIENTEIMP->NOME
		Replace ZA1->ZA1_NREDUZ With CLIENTEIMP->FANTASIA
		Replace ZA1->ZA1_ENDERE With CLIENTEIMP->ENDERECO
		Replace ZA1->ZA1_NUMERO With CLIENTEIMP->NUMERO
		Replace ZA1->ZA1_COMPLE With CLIENTEIMP->COMPLEMENTO
		Replace ZA1->ZA1_EST With CLIENTEIMP->EST
		Replace ZA1->ZA1_CODMUN With CLIENTEIMP->CODMUN
		Replace ZA1->ZA1_CIDADE With CLIENTEIMP->CIDADE
		Replace ZA1->ZA1_PAIS With CLIENTEIMP->PAIS
		Replace ZA1->ZA1_CEP With CLIENTEIMP->CEP
		Replace ZA1->ZA1_PESSOA With CLIENTEIMP->PESSOA
		Replace ZA1->ZA1_TIPO With CLIENTEIMP->TIPOCLI
		Replace ZA1->ZA1_BAIRRO With CLIENTEIMP->BAIRRO
		Replace ZA1->ZA1_CGC With CLIENTEIMP->CGCCPF
		Replace ZA1->ZA1_INSCRI With CLIENTEIMP->INSCR
		Replace ZA1->ZA1_EMAIL With CLIENTEIMP->EMAIL
		Replace ZA1->ZA1_EMAIL2 With CLIENTEIMP->MAILSEC
		Replace ZA1->ZA1_MAILNF With CLIENTEIMP->MAILNF
		Replace ZA1->ZA1_DDD With CLIENTEIMP->DDD
		Replace ZA1->ZA1_TEL With AllTrim(CLIENTEIMP->TEL)
		Replace ZA1->ZA1_RC With AllTrim(CLIENTEIMP->CLI_REPRESENTANTE)
		Replace ZA1->ZA1_REGIAO With CLIENTEIMP->REGIAO
		Replace ZA1->ZA1_TRANSP With CLIENTEIMP->TRANSP
		Replace ZA1->ZA1_OBS With CLIENTEIMP->OBSGERAL
		Replace ZA1->ZA1_PREDIO With CLIENTEIMP->PREDIO
		Replace ZA1->ZA1_REDE With CLIENTEIMP->REDE
		Replace ZA1->ZA1_LOJAS With AllTrim(STR(CLIENTEIMP->LOJAS))
		Replace ZA1->ZA1_FUNCS With AllTrim(Str(CLIENTEIMP->FUNCS))
		Replace ZA1->ZA1_DTREC With stod(SubStr(CLIENTEIMP->DTCAD,7,4)+SubStr(CLIENTEIMP->DTCAD,4,2)+SubStr(CLIENTEIMP->DTCAD,1,2))
		Replace ZA1->ZA1_STATUS With "0"
		MsUnlock('ZA1')
		cUpd := "UPDATE AND_CLIENTES SET CLI_IMPORTADO = 'S' WHERE CLI_CODIGOCLIENTE = '"+CLIENTEIMP->CODGUARANI+"'
		TCSQLEXEC(cUpd)
		IntCliMb()
		CLIENTEIMP->(DbSkip())
	Enddo

Return()

Static Function IntCliMb()

//Processo de integração de clientes Guarani X ERP
//1 - Verifica se já existe o Cnpj:
	dbSelectArea('SA1')
	dbSetOrder(3)
	If dbSeek(xFilial('SA1')+ZA1->ZA1_CGC)
		RecLock('ZA1',.F.)
		Replace ZA1->ZA1_STATUS With "1"
		Replace ZA1->ZA1_LOGIMP With "CLIENTE JA EXISTENTE NO CODIGO: "+SA1->A1_COD+'/'+SA1->A1_LOJA+'-'+SA1->A1_NOME
		Replace ZA1->ZA1_DTIMP With Date()
		Replace ZA1->ZA1_HRIMP With Time()
		MsUnlock('ZA1')

		dbSelectArea('SA3')
		dbSetOrder(1)
		dbSeek(xFilial('SA3')+ZA1->ZA1_RC)
		cMail := AllTrim(SA3->A3_EMAIL)
		cGeren := SA3->A3_GEREN
		cSuper := SA3->A3_SUPER
		If !Empty(cGeren)
			If DbSeek(xFilial('SA3')+cGeren)
				cMail += ';' + AllTrim(SA3->A3_EMAIL)
			EndIf
		EndIf
		If !Empty(cSuper)
			If DbSeek(xFilial('SA3')+cSuper)
				cMail += ';'+AllTrim(SA3->A3_EMAIL)
			EndIf
		EndIf

		cMail += ';tic02@plasticos.com.br'

		cMsg := '<p align="center"><font face="arial" size="5">Recebimento de Cliente Existente Guarani</font></p>'
		cMsg += '<br><table width="100%" height="234" border="0">'
		cMsg += '<tbody>'
		cMsg += '<tr>'
		cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>RC</b></font></td>'
		cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+AllTrim(ZA1->ZA1_RC)+' - '+RetField('SA3',1,xFilial('SA3')+ZA1->ZA1_RC,'A3_NOME')+'</font></td></tr>'
		cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>CNPJ</b></font></td>'
		cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+Transform(SA1->A1_CGC, PesqPict("SA1","A1_CGC"))+'</font></td></tr>'
		cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Razão Social</b></font></td>'
		cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+SA1->A1_NOME+'</font></td></tr>'
		cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Nome Fantasia</b></font></td>'
		cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+SA1->A1_NREDUZ+'</font></td></tr>'
		cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Resumo Operação</b></font></td>'
		cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">Cliente já existente na base de dados. Favor entrar em contato com seu gestor.</font></td></tr>'
		cMsg += '<br>*Este é um e-mail gerado automaticamente, favor não reponder ao mesmo. Em caso de dúvidas, entre em contato com seu gestor.'
		U_MBEnvMail('Recepção de Cliente Existente Guarani [RC '+AllTrim(SA3->A3_COD)+'-'+AllTrim(SA3->A3_NOME)+'][Cliente '+AllTrim(SA1->A1_NREDUZ)+']',cMail,'',cmsg,'')
		Return()
	EndIf

//Verifica se já existe "raiz" do cnpj. (Grupo)
	cAliasGrp := GetNextAlias()
	cQry := "SELECT ISNULL(MAX(A1_LOJA),0) LOJA "
	cQry += "FROM "+RetSqlname('SA1')+" SA1 "
	cQry += "WHERE SA1.A1_FILIAL = '"+xFilial('SA1')+"' "
	cQry += "AND SUBSTRING(SA1.A1_CGC,1,8) = '"+SubStr(ZA1->ZA1_CGC,1,8)+"' "
	cQry += "AND SA1.D_E_L_E_T_ = ' ' "
	dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQry),caliasGrp,.T.,.T.)

	If Val((caliasGrp)->LOJA) > 0

	Else

		cAliasCod := GetNextAlias()
		cQry := " SELECT MAX(A1_COD) CODIGO FROM "+RetSqlName('SA1')+" SA1 WHERE A1_FILIAL ='"+xFilial('SA1')+"' AND SA1.D_E_L_E_T_ = ' ' AND A1_COD < '02254 '"
		dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQry),cAliascod,.T.,.T.)
		cCodCli := Soma1((cAliasCod)->CODIGO)
		cLjcli := '01'

	EndIf
	Conout('[INTCLIMB] Criando Novo Registro SA1 - '+CLIENTEIMP->CODGUARANI +' Codigo ERP:'+cCodCli+'/'+cLjcli)
	RecLock('SA1',.T.)
	Replace SA1->A1_FILIAL With xFilial('SA1')
	Replace SA1->A1_COD With cCodCli
	Replace SA1->A1_LOJA With cLjcli
	Replace SA1->A1_NOME With ZA1->ZA1_NOME
	Replace SA1->A1_NREDUZ With ZA1->ZA1_NREDUZ
	Replace SA1->A1_CGC With ZA1->ZA1_CGC
	Replace SA1->A1_TIPO with ZA1->ZA1_TIPO
	Replace SA1->A1_INSCR With ZA1->ZA1_INSCRI
	Replace SA1->A1_DDD With ZA1->ZA1_DDD
	Replace SA1->A1_TEL With ZA1->ZA1_TEL
	Replace SA1->A1_PESSOA With ZA1->ZA1_PESSOA
	Replace SA1->A1_COMPLEM with ZA1->ZA1_COMPLE
	Replace SA1->A1_BAIRRO With ZA1->ZA1_BAIRRO
	Replace SA1->A1_COD_MUN With ZA1->ZA1_CODMUN
	Replace SA1->A1_EST With ZA1->ZA1_EST
	Replace SA1->A1_MUN With ZA1->ZA1_CIDADE
	Replace SA1->A1_PAIS With ZA1->ZA1_PAIS
	Replace SA1->A1_CEP with Replace(ZA1->ZA1_CEP,'-','')
	Replace SA1->A1_EMAIL With ZA1->ZA1_EMAIL
	Replace SA1->A1_ZZMAIL2 With ZA1->ZA1_EMAIL2
	Replace SA1->A1_VEND With ZA1->ZA1_RC
	Replace SA1->A1_TRANSP With ZA1->ZA1_TRANSP
	Replace SA1->A1_ZZTPBOL With '2'
	Replace SA1->A1_ZZTXBOL With '2'
	Replace SA1->A1_ZZOBS With ZA1->ZA1_OBS
	Replace SA1->A1_XCODGUA With ZA1->ZA1_CODGRN
	Replace SA1->A1_DTCAD With ZA1->ZA1_DTREC
	Replace SA1->A1_END With AllTrim(ZA1->ZA1_ENDERE)+', '+AllTrim(ZA1->ZA1_NUMERO)
	Replace SA1->A1_CODPAIS With "01058" //Padrão SX3
	Replace SA1->A1_MSBLQL With '2'
	MsUnlock('SA1')
	Conout('[INTCLIMB] Finalizado Novo Registro SA1 - '+CLIENTEIMP->CODGUARANI )
	RecLock('ZA1',.F.)
	Replace ZA1->ZA1_STATUS With "1"
	Replace ZA1->ZA1_CODERP With SA1->A1_COD+SA1->A1_LOJA
	Replace ZA1->ZA1_DTIMP With Date()
	Replace ZA1->ZA1_HRIMP With Time()
	Conout('[INTCLIMB] Alterado Registro ZA1 - Concluido! -  '+CLIENTEIMP->CODGUARANI )
	Msunlock('ZA1')

	dbSelectArea('SA3')
	dbSetOrder(1)
	dbSeek(xFilial('SA3')+SA1->A1_VEND)
	cMail := AllTrim(SA3->A3_EMAIL)
	cGeren := SA3->A3_GEREN
	cSuper := SA3->A3_SUPER
	If !Empty(cGeren)
		If DbSeek(xFilial('SA3')+cGeren)
			cMail += ';' + AllTrim(SA3->A3_EMAIL)
		EndIf
	EndIf
	If !Empty(cSuper)
		If DbSeek(xFilial('SA3')+cSuper)
			cMail += ';'+AllTrim(SA3->A3_EMAIL)
		EndIf
	EndIf

	cMail += ';tic02@plasticos.com.br'
	cMsg := '<p align="center"><font face="arial" size="5">Recebimento de Cliente Guarani</font></p>'
	cMsg += '<img src ="http://plasticosmb.com.br/images/png/logo.png" width="140">'
	cMsg += '<br><table width="100%" height="234" border="0">'
	cMsg += '<tbody>'
	cMsg += '<tr>'
	cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>RC</b></font></td>'
	cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+AllTrim(SA1->A1_VEND)+' - '+RetField('SA3',1,xFilial('SA3')+SA1->A1_VEND,'A3_NOME')+'</font></td></tr>'
	cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>CNPJ</b></font></td>'
	cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+Transform(SA1->A1_CGC, PesqPict("SA1","A1_CGC"))+'</font></td></tr>'
	cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Razão Social</b></font></td>'
	cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+SA1->A1_NOME+'</font></td></tr>'
	cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Nome Fantasia</b></font></td>'
	cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+SA1->A1_NREDUZ+'</font></td></tr>'

	cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Estado</b></font></td>'
	cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+SA1->A1_EST+'</font></td></tr>'

	cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Cidade</b></font></td>'
	cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+SA1->A1_MUN+'</font></td></tr>'

	cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Código Gerado</b></font></td>'
	cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+SA1->A1_COD+'/'+SA1->A1_LOJA+'</font></td></tr>'
	cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Resumo Operação</b></font></td>'
	cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">Cliente Cadastrado com Sucesso!</font></td></tr>'
	U_MBEnvMail('Inclusão de Clientes Guarani [RC '+AllTrim(SA3->A3_COD)+'-'+AllTrim(SA3->A3_NOME)+'][Cliente '+AllTrim(SA1->A1_NREDUZ)+']',cMail,'',cmsg,'')
Return()

User Function VerClGrn()
	cCadAnt := cCadastro
	cCadastro := "Cadastro Cliente Guarani - "+ZA1->ZA1_NOME
	FWMsgRun(, {|| AxVisual('ZA1',ZA1->(Recno()),2) }, "Processando", "Abrindo Cadastro...")
	cCadastro := cCadAnt
Return()

User Function VerClPrt()

	If !Empty(ZA1->ZA1_CODERP)
		cCadAnt := cCadastro
		dbSelectArea('SA1')
		dbSetOrder(1)
		dbSeek(xFilial('SA1')+ZA1->ZA1_CODERP)
		cCadastro := 'Cadastro Efetivado Guarani - '+ SA1->A1_NOME
		FWMsgRun(, {|| AxVisual('SA1',SA1->(Recno()),2) }, "Processando", "Abrindo Cadastro "+SA1->A1_COD+SA1->A1_LOJA+'-'+SA1->A1_NOME  )
		cCadastro := cCadAnt
	Else
		MsgAlert('Cadastro não efetivado.')
	EndIf

Return()

User Function TstMailPv()

	MsgRun("Preparando Ambiente","Teste Envio E-Mail" , { || RPCSetEnv( '01', '01', ,,,, {}) } )
	dbSelectArea('SC5')
	dbSetOrder(1)
	dbSeek('01125316')

	cMsgInt := 'Teste Envio e-mail.'
	cMsgPoli := SC5->C5_ZMENSTA

	Conout('[IMPPEDMB] - GERANDO COPIA DE PEDIDO...'+SC5->C5_NUM)
	cPdf := U_MBRFAT01('GUARANI')
	Conout('[IMPPEDMB] - Gerado arquivo '+cPdf)
	Sleep(100)
	//MbMailPv(cPdf)
	Conout('[IMPPEDMB] - PROCESSO FINALIZADO ' + SC5->C5_NUM)
	Conout('[IMPPEDMB ]-------------------FINAL------------------')

Return()

User Function ImpPedMB()

	local xcR :=	Char(13) + Char(10)

	MsgRun("Preparando Ambiente","Importação de Pedidos MB" , { || RPCSetEnv( '01', '01', ,,,, {}) } )
	
	FWMsgRun(, {|| U_AFVImpCli() }, "Processando", "Sincronizando Clientes Guarani...")
	FWMsgRun(, {|| GrIntGrn() }, "Processando", "Sincronizando Pedidos Guarani...")
	
	Conout('[IMPPEDMB] - FINALIZANDO JOB COM O SERVIDOR')
	
	RPCClearEnv()

Return()

Static Function GrIntGrn()

	local xcR :=	Char(13) + Char(10)
	Local p

	ArqTrab('pedidos')
	cMsgInt := ''
	Conout('[IMPPEDMB] - ETATA 01 - INTEGRACAO FTP '+ Time())
	DbSelectArea("PEDIDO")
	DbGotop()
	ProcRegua(PEDIDO->(Recno()))
	While !PEDIDO->(Eof())
	Conout('[IMPPEDMB] - ETAPA 01 - VERIFICANDO PEDIDO GUARANI '+ PEDIDO->HPC_NUMPEDIDOEMP)
		IncProc("Pedido: "+PEDIDO->HPC_NUMPEDIDOEMP)
		cLogImp := ''
		If Upper(AllTrim(GetEnvServer())) == "GUARANIDEV"
			pedGuarani := "X"+Padr(PEDIDO->HPC_NUMPEDIDOEMP,Tamsx3("ZB5_PEDEMP")[1])
		Else
			pedGuarani := Padr(PEDIDO->HPC_NUMPEDIDOEMP,Tamsx3("ZB5_PEDEMP")[1])
		EndIF
		If Len(AllTrim(PEDIDO->CODCLI)) > 8 //Verifico a analise do cnpj...
			dbSelectArea('SA1')
			dbSetOrder(3)
			If dbSeek(xFilial('SA1')+PEDIDO->CNPJ)
				cCodCli := SA1->A1_COD+SA1->A1_LOJA
				cLogImp := 'CLIENTE ENCONTRADO PELO CNPJ'
				Conout('IMPPEDMB - '+cLogImp)
			Else
				cCodCli := '        '
				cLogImp := 'SEM CLIENTE NO SISTEMA'
				Conout('IMPPEDMB - '+cLogImp)
			EndIf
		Else
			cCodCli := PEDIDO->CODCLI
			Conout('IMPPEDMB - Utilizando Cliente da Base...')
		EndIf
		DbSelectArea("ZB5")
		DbSetOrder(1)
		If !DbSeek(xFilial("ZB5")+pedGuarani)
			Conout('[IMPPEDMB] - INCLUINDO PEDIDO '+PEDIDO->HPC_NUMPEDIDOEMP)
			RecLock("ZB5",.T.)
			ZB5->ZB5_IMPORT	:= '0'
			ZB5->ZB5_FILIAL	:= xFilial("ZB5")
			ZB5->ZB5_STATUS := "AGUARDANDO..."
			ZB5->ZB5_PEDEMP	:= pedGuarani
			ZB5->ZB5_PEDSFA	:= PEDIDO->HPC_NUMPEDIDOSFA
		Else
			RecLock("ZB5",.F.)
		EndIf
		lFlex     := .F.
		aPrazoOri := {}
		aPrazo    := {}
		nDias     := 0
		nMediaP   := 0
		cPrazoM   := ''
		//Analise Prazo Negociado....-----------------------------
		If !Empty(AllTrim(PEDIDO->PRAZO))
			aPrazoOri := StrTokarr2(PEDIDO->PRAZO,'/')
		EndIf

		If Len(aPrazoOri) > 0
			For p := 1 To Len(aPrazoOri)
				If Val(aPrazoOri[p]) > 0
					aAdd(aPrazo,Val(aPrazoOri[p]))
					nDias += Val(aPrazoOri[p])
				EndIf
			Next p
			nMediaP := nDias/Len(aPrazo)
			For p:= 1 To Len(aPrazo)
				cPrazoM += Alltrim(Str(aprazo[p]))+'/'
			Next P
		EndIf
		//-------------------------------------------------------

		ZB5->ZB5_IMPORT	:= '0'
		ZB5->ZB5_SEQUEN	:= StrZero(PEDIDO->HPC_SEQUENCIAL,6)
		ZB5->ZB5_CLIENT	:= cCodCli//Substr(PEDIDO->CODCLI,1,8)
		ZB5->ZB5_DTPED	:= CTOD(PEDIDO->HPC_DTPEDIDO)
		ZB5->ZB5_ORIGEM	:= PEDIDO->HPC_ORIGEMPEDIDO
		ZB5->ZB5_TPPED	:= PEDIDO->HPC_CODIGOTIPOPEDIDO
		ZB5->ZB5_FRMPGT	:= PEDIDO->HPC_FORMAPAGAMENTO
		ZB5->ZB5_PLANO	:= PEDIDO->HPC_PLANOPAGAMENTO
		ZB5->ZB5_COND	:= AllTrim(PEDIDO->CONDPG)
		ZB5->ZB5_VEND	:= StrZero(PEDIDO->HPC_REPRESENTANTE,3)
		ZB5->ZB5_TRANSP	:= PEDIDO->HPC_TRANSPORTADORA
		ZB5->ZB5_TABELA	:= PEDIDO->HPC_TABELAPRECO
		ZB5->ZB5_FRETMB := IF(ALLTRIM(PEDIDO->HPC_DESCRICAOFRETE)=="C",'2',IF(ALLTRIM(PEDIDO->HPC_DESCRICAOFRETE)=="F",'4',IF(ALLTRIM(PEDIDO->HPC_DESCRICAOFRETE)=="S",'3','1')))
		ZB5->ZB5_DTSINC	:= PEDIDO->HPC_DATASINCRONIZACAO
		ZB5->ZB5_DTIMP	:= DATE()
		ZB5->ZB5_HRIMP	:= TIME()
		ZB5->ZB5_OBS	:= PEDIDO->HPC_OBSERVACAOFAT
		ZB5->ZB5_PEDCLI	:= PEDIDO->HPC_ORDEMCOMRA
		ZB5->ZB5_XDESC  := PEDIDO->HPC_DESCONTOACUMULADO // DESCONTOACUMULADO %
		ZB5->ZB5_LOGIMP := cLogImp
		If cLogImp == 'SEM CLIENTE NO SISTEMA'
			ZB5->ZB5_IMPORT := 'C'
		EndIf
		
		ZB5->ZB5_CNPJ   := PEDIDO->CNPJ
		ZB5->ZB5_CLIGRN := PEDIDO->CODCLI
		ZB5->ZB5_OBSINT := Trim(PEDIDO->OBSINT)
		ZB5->ZB5_XDTFAT := ctod(PEDIDO->XDTFAT)
		ZB5->ZB5_XDTENT := cTod(PEDIDO->XDTENT)
		ZB5->ZB5_XPRZME := nMediaP
		ZB5->ZB5_XVENCT := cPrazoM

		//Verifica Existencia de Preposto
		dbSelectArea('SA3')
		dbSetOrder(1)
		If dbSeek(xFilial('SA3')+ZB5->ZB5_VEND)
			If SA3->A3_XPREPDE != '      '
				ZB5->ZB5_VEND := SA3->A3_XPREDPE
			EndIf
		EndIf

		ZB5->(MsUnlock())

		_cItem := "01"

		xcQuery := 			"SELECT "
		xcQuery += xcR + 	"	HPI_SEQUENCIAL numSequen, "
		xcQuery += xcR + 	"	HPI_CODIGOPRODUTO codProd, HPI_DESCRICAOPRODUTO descProd, "
		xcQuery += xcR + 	"	HPI_QTDEVENDIDA qtdeVend, HPI_VALORVENDA vlrVenda, "
		xcQuery += xcR + 	"	HPI_VALORTOTAL vlrTotal, HPI_ALIQUOTAIPI aliqIpi, "
		xcQuery += xcR + 	"	HPI_VALORIPI vlrIpi, HPI_VALORST vlrSt, "
		xcQuery += xcR + 	"	HPI_CODIGOTABELA tabItens, HPI_VALORTABELA tabValor, HPI_NCM ncmProd, "
		xcQuery += xcR + 	"	HPI_DESCONTO desconto, HPI_VALORDESCONTO vlrDesc, HPI_CODIGOCOMISSAO XREGRACOM,"
		xcQuery += xCr +    "   HPI_PERCENTUALCOMISSAO PERCOMISS, HPI_VALORCOMISSAO VALCOMISS,HPI_VALORBASECOMISSAO BASECOMISS "
		xcQuery += xcR + 	"FROM "
		xcQuery += xcR + 	"	AND_HISTPEDITENS ITENS "
		xcQuery += xcR + 	"WHERE "
		xcQuery += xcR + 	"	HPI_NUMPEDIDOEMP = '" + Replace(pedGuarani,'X','') + "' "

		MemoWrite("\sql\Itens Nao Importados ainda.SQL",xcQuery)

		if select("ITENS") > 0
			ITENS->(dbclosearea())
		endif
		TcQuery StrTran(xcQuery,xcR,"") New Alias ITENS
		
		DbSelectArea("ITENS")
		DbGotop()
		While !ITENS->(Eof())
			DbSelectArea("ZB6")
			DbSetOrder(1)
			If DbSeek(xFilial("ZB6")+pedGuarani+StrZero(ITENS->numSequen,6))
				RecLock("ZB6",.F.)
			Else
				RecLock("ZB6",.T.)
				ZB6->ZB6_FILIAL	:= xFilial("ZB6")
				ZB6->ZB6_PEDEMP	:= pedGuarani
				ZB6->ZB6_SEQUEN	:= StrZero(ITENS->numSequen,9)
			EndIf

			dbSelectArea('DA0')
			dbSetOrder(1)
			dbSeek(xFilial('DA0')+ITENS->tabItens)
			Replace ZB6->ZB6_TPCOMI With DA0->DA0_XTPCOM
			
			If DA0->DA0_XTPCOM == 'F'	
				Replace ZB6->ZB6_BASCOM With ITENS->BASECOMISS
				Replace ZB6->ZB6_PCOMIS With ITENS->PERCOMISS
				Replace ZB6->ZB6_COMISS With ITENS->VALCOMISS
				lFlex := .T.
			EndIf

			ZB6->ZB6_ITEM	:= _cItem
			ZB6->ZB6_COD	:= ITENS->codProd
			ZB6->ZB6_DESCRI	:= ITENS->descProd
			ZB6->ZB6_QTDVEN	:= ITENS->qtdeVend
			ZB6->ZB6_PRCVEN	:= ITENS->vlrVenda
			ZB6->ZB6_TABELA	:= ITENS->tabItens
			ZB6->ZB6_PRUNIT	:= ITENS->tabValor
			ZB6->ZB6_VALOR	:= ITENS->vlrTotal
			ZB6->ZB6_IPI	:= ITENS->aliqIpi
			ZB6->ZB6_VALIPI	:= ITENS->vlrIpi
			ZB6->ZB6_VALST	:= ITENS->vlrSt
			ZB6->ZB6_NCM	:= ITENS->ncmProd
			ZB6->ZB6_DESCON	:= ITENS->desconto
			ZB6->ZB6_VALDES	:= ITENS->vlrDesc
			ZB6->ZB6_XREGRA := ITENS->XREGRACOM
			Replace ZB6->ZB6_BASCOM With ITENS->BASECOMISS
			Replace ZB6->ZB6_PCOMIS With ITENS->PERCOMISS
			Replace ZB6->ZB6_COMISS With ITENS->VALCOMISS
			
			ZB6->(MsUnlock())
			_cItem := Soma1(_cItem)

			ITENS->(DbSkip())
		EndDo
		ITENS->(DbCloseArea())
		
		If lFlex
			RecLock('ZB5',.F.)
			Replace ZB5->ZB5_TPCOMI With ZB6->ZB6_TPCOMI
			Replace ZB5->ZB5_PCOMIS With PEDIDO->HPC_PERCENTUALCOMISSAO
			Replace ZB5->ZB5_BASECO With PEDIDO->HPC_VALORBASECOMISSAO
			Replace ZB5->ZB5_VALCOM With PEDIDO->HPC_VALORCOMISSAO
			MsUnlock('ZB5')
		EndIf

		cUpd := "UPDATE AND_HISTPEDCAB SET HPC_IMPORTADO = 'S' WHERE HPC_NUMPEDIDOEMP  = '"+AllTrim(pedGuarani)+"'
		Conout('[IMPPEDMB] Query: '+cUpd)
		TCSQLEXEC(cUpd)
		PEDIDO->(DbSkip())
	EndDo
	PEDIDO->(DbCloseArea())
	Conout('[IMPPEDMB] FINALIZADA ETAPA 01 - IMPORTACAO DE PEDIDOS FTP ')
	Begin Transaction
	GrPvGrn()
	End Transaction
	//DBCommitAll()
Return()

Static Function GrPvGrn()

Local p
Local t
Local nItFeira

Conout('[IMPPEDMB] - ETAPA 02 - IMPORTACAO PEDIDOS TOTVS.')
dbSelectArea('ZB5')
ZB5->(dbSetOrder(1))
ZB5->(dbGoTop())
lMsgInt := .F.

While !(ZB5->(Eof()))

	If ZB5->ZB5_IMPORT == '0' .Or. ZB5->ZB5_IMPORT == 'C'//Pedidos Não importados

		/*If AllTrim(ZB5->ZB5_PEDEMP) !='230728171233327'
			ZB5->(dbSkip())
			Loop
		EndIf*/
		
		If ZB5->ZB5_IMPORT == 'C'
			Conout('[IMPPEDMB] - Verificando Cadastro de cliente...' )
			dbSelectArea('SA1')
			dbSetOrder(3)
			If dbSeek(xFilial('SA1')+ZB5->ZB5_CNPJ )
				RecLock('ZB5',.F.)
				Replace ZB5->ZB5_CLIENT With SA1->A1_COD+SA1->A1_LOJA
				Replace ZB5->ZB5_IMPORT With "0"
				MsUnLock('ZB5')
			Else
				Conout('[IMPPEDMB] - Cliente não encontrado... pulando pedido...' )
				ZB5->(dbSkip())
				Loop
			EndIf
		EndIf
		
		Conout('[IMPPEDMB] - INICIANDO IMPORTACAO DO PEDIDO '+ ZB5->ZB5_PEDEMP)
		cMsgPoli := ''
		lFeirinha := .F.
		lLead := .F.
		lBloq := .F.
		aBloq := {}
		cStat := ''
		aItFeira := {}
		RecLock('ZB5',.F.)
		Replace ZB5->ZB5_IMPORT With '9'
		Replace ZB5->ZB5_STATUS With 'PROCESSANDO...'
		MsUnlock('ZB5')
		//cNumPed := U_numSC5()		// Delatorre 03/03/2022
		cNumPed	:= GetSXENum("SC5","C5_NUM") 
		cNumVend := ZB5->ZB5_VEND//'444' ////ZB5->ZB5_VEND
		cMsgInt := ''
		
		dbSelectArea('SA3')
		dbSetOrder(1)
		dbSeek(xFilial('SA3')+cNumVend)

		dbSelectArea('SA1')
		dbSetOrder(1)
		dbSeek(xFilial('SA1')+ZB5->ZB5_CLIENT)

		dbSelectArea('SE4')
		dbSetOrder(1)
		dbSeek(xFilial('SE4')+ZB5->ZB5_COND)

		If AllTrim(SA1->A1_XSITCLI) == 'INATIVO'
			aAdd(aBloq,'[CADASTRO] CLIENTE INATIVO')
		EndIf

		If AllTrim(SA1->A1_XSITCLI) == 'LEAD'
			aAdd(aBloq,'[CADASTRO] CLIENTE LEAD')
		EndIf

		If SA1->A1_MSBLQL == '1'
			aAdd(aBloq,'[CADASTRO] CLIENTE BLOQUEADO')
		EndIf

		lTab01   := .F.
		lDescT01 := .F.
		//Inicia Gravação SC5
		RecLock('SC5',.T.)
		Replace SC5->C5_FILIAL With xFilial('SC5')
		Replace SC5->C5_NUM With cNumPed
		Replace SC5->C5_TIPO With 'N'// ZB5->ZB5_TPPED
		Replace SC5->C5_TPFRETE With If(ZB5->ZB5_FRETMB=='2','C','F')
		Replace SC5->C5_FRETEMB With ZB5->ZB5_FRETMB
		Replace SC5->C5_CLIENT With SubStr(ZB5->ZB5_CLIENT,1,6)
		Replace SC5->C5_CLIENTE With SC5->C5_CLIENT
		Replace SC5->C5_LOJACLI With SubStr(ZB5->ZB5_CLIENT,7,2)
		Replace SC5->C5_LOJAENT With SC5->C5_LOJACLI
		Replace SC5->C5_TRANSP With ZB5->ZB5_TRANSP
		Replace SC5->C5_REDESP With ZB5->ZB5_TRANSP
		Replace SC5->C5_TABELA With ZB5->ZB5_TABELA
		Replace SC5->C5_VEND1 With  cNumVend//If(Upper(GetEnvServer())=='GUARANIDEV','444',cNumVend)
		Replace SC5->C5_VEND2 With SA3->A3_SUPER
		Replace SC5->C5_VEND3 With SA3->A3_GEREN
		Replace SC5->C5_VEND4 With "001"
		Replace SC5->C5_EMISSAO With ZB5->ZB5_DTPED
		Replace SC5->C5_CONDPAG With ZB5->ZB5_COND
		Replace SC5->C5_MENNOTA With If(!Empty(ZB5->ZB5_PEDCLI),'ORDEM COMPRA '+ZB5->ZB5_PEDCLI,'')
		Replace SC5->C5_XPEDEMP With ZB5->ZB5_PEDEMP
		Replace SC5->C5_ZZOBPED With If(Upper(GetEnvServer())=='GUARANIDEV','PEDIDO TESTE',ZB5->ZB5_OBS)
		Replace SC5->C5_MOEDA With 1
		Replace SC5->C5_ZZMGDES With '1'
		Replace SC5->C5_TIPOCLI With SA1->A1_TIPO
		Replace SC5->C5_XHRIMP With Time()
		Replace SC5->C5_XTPCOMI With ZB5->ZB5_TPCOMI
		Replace SC5->C5_ZBASCOM With ZB5->ZB5_BASECO
		Replace SC5->C5_ZPCOMIS With ZB5->ZB5_PCOMIS
		Replace SC5->C5_ZVALCOM With ZB5->ZB5_VALCOM
		Replace SC5->C5_XOBSINT With ZB5->ZB5_OBSINT
		Replace SC5->C5_XDTFATU With ZB5->ZB5_XDTFAT
		Replace SC5->C5_XDTENTR With ZB5->ZB5_XDTENT
		Replace SC5->C5_XPRZMED With ZB5->ZB5_XPRZME 
		Replace SC5->C5_XVENCTO With ZB5->ZB5_XVENCT
		Replace SC5->C5_XPDESC  With ZB5->ZB5_XDESC // DESCONTOACUMULADO %
		
		dDtEnt := ZB5->ZB5_XDTENT
		dDtFat := ZB5->ZB5_XDTFAT
		Do CASE
		Case ZB5->ZB5_TPPED == 'C'
			cZZTpOp := '12'
		Case ZB5->ZB5_TPPED == 'B'
			cZZTpOp := '04'
		Case ZB5->ZB5_TPPED == 'E'
			cZZTpOp := '09'
		Case ZB5->ZB5_TPPED == 'N'
			cZZTpOp := '01'
		OTHERWISE
			cZZTpOp := '99'
		EndCase

		If fTab29()
			cZZTpOp := '05'
		EndIf

		Replace SC5->C5_ZCALFRT With 'S'
		Replace SC5->C5_SLENVT With '2'
		Replace SC5->C5_RET20G With 'N'
		Replace SC5->C5_ZFRECOM With 'S'
		Replace SC5->C5_BANCO With '001'
		Replace SC5->C5_ZZTPOPE With cZZTpOp
		Replace SC5->C5_ZZNOMFC With SA1->A1_NOME
		Replace SC5->C5_ZZDTENT With ZB5->ZB5_XDTENT
		Replace SC5->C5_ZZTPBOL With SA1->A1_ZZTPBOL
		//Replace SC5->C5_ZZOBPED With 'Teste Integracao Guarani Cockpit.'
		//Tratamento de Juros......
		If SA1->A1_DTCAD > stod('20181231') .And. SA1->A1_XCOBJUR <> 'N' .AND. Empty(SA1->A1_GRPVEN)
			If SE4->E4_XPRZMED >= 60
				SC5->C5_XPERJUR := 1.5
			ElseIf SE4->E4_XPRZMED >= 90 
				SC5->C5_XPERJUR := 3
			EndIf
		EndIf
		//----------------------------
		SC5->C5_ZCALSUF := SA1->A1_CALCSUF
		SC5->C5_ZZOBCAD := If(SA1->A1_MSBLQL == '1','Cliente Bloqueado','')
		SC5->C5_ZZTPBOL := SA1->A1_ZZTPBOL
		SC5->C5_XCOMCLI	:=	SA1->A1_COMIS
		SC5->C5_ZZNOMFC	:=	SA1->A1_NOME
		SC5->C5_XCIDADE	:=	ALLTRIM(SA1->A1_MUN) + ' - ' + SA1->A1_EST
		SC5->C5_XEST	:=	SA1->A1_EST
		SC5->C5_XCOMRPD	:=	SA3->A3_ZZPMIN
		SC5->C5_XCOMRPA	:=	SA3->A3_ZZPMAX

		//Tratamento politica de supervisores NO/NE

		If AllTrim(SC5->C5_VEND1)== "133" .Or. AllTrim(SC5->C5_VEND1)== "308"

			Do CASE	
				Case SC5->C5_XEST $ 'AM/RR/AP/PA/TO/RO/AC'
					SC5->C5_VEND2 := "975"
			
				Case SC5->C5_XEST $ 'MA/PI/CE/RN/PE/PB/SE/AL/BA'
					SC5->C5_VEND2 := '981'
				
				OTHERWISE
					SC5->C5_VEND2 := '974'
			ENDCASE
		
		EndIf

		//-----------------------------------------

		//Tratamento Prazo Médio....
		Conout('[IMPPEDMB] Verificando Prazo...')
		If AllTrim(ZB5->ZB5_FRMPGT) != 'PA'
			Conout('[IMPPEDMB] Prazo Flex.')
			If Empty(SC5->C5_XVENCTO) .And. SubStr(SC5->C5_CONDPAG,3,1) $ "F/M"
				SC5->C5_CONDPAG := "001"
			ElseIf !Empty(SC5->C5_XVENCTO)
				Conout('[IMPPEDMB] Prazo Recebido '+SC5->C5_XVENCTO)
				cXCond := BuscaCond(AllTrim(SC5->C5_XVENCTO))
				If !Empty(cXCond)
					SC5->C5_CONDPAG := cXCond
				EndIf
			EndIf

		//Caso pedido seja ANTECIPADO, força entrada no pgto a vista
		Else
			Conout('[IMPPEDMB] Pagto a vista!')
			Replace SC5->C5_CONDPAG With '001'
		EndIf
		Conout('[IMPPEDMB] Efetivando Gravacao SC5')
		ConfirmSX8()
		MsUnlock('SC5')

		//Inicia Gravação SC6

		_cItem := "01"
		nC5Calor   := 0
		nC5VlrBut  := 0
		nC5XCustos := 0
		nC5XvlDesc := 0
		nC5ZFrete  := 0
		nC5DespFx  := 0
		nC5XvlIcms := 0
		nC5xVlPis  := 0
		nC5XVlCofi := 0
		nC5XIRCSLL := 0
		nC5XMGerro := 0
		nC5XMARKET := 0
		nC5xVerba  := 0
		nC5XManga  := 0
		nC5ZBasCom := 0
		nC5ZValCom := 0
		nC5xVlComG := 0
		nC5XlvComd := 0
		nC5PesBru  := 0
		nC5Peso    := 0
		nC5Volume  := 0
		nC5ZZCuba  := 0
		lImport := .F.

		dbSelectArea('ZB6')
		DbSetOrder(1)
		DbGoTop()
		dbSeek(xFilial('ZB6')+ZB5->ZB5_PEDEMP)
		While !ZB6->(Eof()) .And. ZB6->ZB6_FILIAL+ZB6->ZB6_PEDEMP == xFilial('ZB6')+ZB5->ZB5_PEDEMP

			dbSelectArea('SB1')
			dbSetOrder(1)
			dbSeek(xFilial('SB1')+ZB6->ZB6_COD)

			dbSelectArea('DA0')
			dbSetOrder(1)
			dbSeek(xFilial('DA0') + ZB6->ZB6_TABELA)

			dbSelectArea('DA1')
			dbSetOrder(1)
			dbSeek(xFilial("DA1") + ZB6->ZB6_TABELA + ZB6->ZB6_COD)

			aliqIcms := 0

			If DA0->DA0_XFEIRA == 'S' //ZB6->ZB6_TABELA $ '003/006/007/008/021/023/034/042/053/640/663/704/810' .Or. DA0->DA0_XFEIRA == 'S'
				lFeirinha := .T.
				aAdd(aItFeira, { ZB6->ZB6_TABELA, ZB6->ZB6_COD, ZB6->ZB6_QTDVEN, If(DA1->DA1_QTDFEI == 0, SB1->B1_CONV, DA1->DA1_QTDFEI), round((ZB6->ZB6_QTDVEN / DA1->DA1_QTDFEI),2) } )
			EndIf

			RecLock('SC6',.T.)

			nDescZB6 := ZB6->ZB6_DESCON
			If ZB6->ZB6_DESCON >= 100
				nDescZB6 := 99
			EndIf

			If ZB6->ZB6_DESCON <=-100
				nDescZB6 := -99
			EndIf
		
			Replace SC6->C6_FILIAL With xFilial('SC6')
			Replace SC6->C6_NUM With cNumPed
			Replace SC6->C6_ITEM with _cItem
			Replace SC6->C6_PRODUTO With ZB6->ZB6_COD
			Replace SC6->C6_XITEORI With ZB6->ZB6_COD
			Replace SC6->C6_XPEDEMP With SC5->C5_XPEDEMP
			Replace SC6->C6_DESCRI With SB1->B1_DESC
			Replace SC6->C6_PRUNIT With ZB6->ZB6_PRUNIT
			Replace SC6->C6_QTDVEN With ZB6->ZB6_QTDVEN
			Replace SC6->C6_XQTDORI With ZB6->ZB6_QTDVEN
			Replace SC6->C6_PRCVEN With ZB6->ZB6_PRCVEN
			Replace SC6->C6_ZPRCUNI With SC6->C6_PRCVEN
			Replace SC6->C6_PRUNIT With ZB6->ZB6_PRCVEN
			Replace SC6->C6_VALOR With SC6->C6_PRCVEN*SC6->C6_QTDVEN//ZB6->ZB6_VALOR
			Replace SC6->C6_ZTABELA With ZB6->ZB6_TABELA
			Replace SC6->C6_LOCAL With '10' //Fixo conforme analise nas procedures.
			Replace SC6->C6_CLI With SC5->C5_CLIENT
			Replace SC6->C6_LOJA With SC5->C5_LOJACLI
			Replace SC6->C6_UM With SB1->B1_UM
			Replace SC6->C6_SEGUM With SB1->B1_SEGUM
			//Replace SC6->C6_ZZTPOPE With SC5->C5_ZZTPOPE
			//Tratamento para verificar item tipo RI para utilizar operação de importação "05"
			
			If RetField('SB1',1,xFilial('SB1')+SC6->C6_PRODUTO,'B1_TIPO')=="RI"
				Replace SC6->C6_ZZTPOPE With "05"
				lImport := .T.
				Conout('[IMPEDMB] [Pedido '+SC5->C5_NUM+'] Utilizando Operacao 05 para item importado.')
			Else
				Replace SC6->C6_ZZTPOPE With SC5->C5_ZZTPOPE
			EndIf
			
			Replace SC6->C6_ZTABELA With ZB6->ZB6_TABELA
			Replace SC6->C6_ZZCUBA With round(U_MBCALCUB(SC6->C6_PRODUTO,SC6->C6_QTDVEN,.T.),2)
			Replace SC6->C6_XPRCTAB With DA1->DA1_PRCVEN
			Replace SC6->C6_ZPRTAB With DA1->DA1_PRCVEN
			Replace SC6->C6_XVLDESC With ZB6->ZB6_VALDES*SC6->C6_QTDVEN
			Replace SC6->C6_XPERDES With nDescZB6//ZB6->ZB6_DESCON
			Replace SC6->C6_ZBASCOM With ROUND(SC6->C6_ZPRCUNI * SC6->C6_QTDVEN, 2)
			Replace SC6->C6_MSBLQL With '2'
			Replace SC6->C6_RATEIO With '2'
			Replace SC6->C6_TPOP With 'F'
			Replace SC6->C6_INTROT With '1'
			xfPedido()
			Replace SC6->C6_XVLRBRU	With round((SC6->C6_XPRCTAB*SC6->C6_QTDVEN) + (SC5->C5_XPERJUR*SC6->C6_VALOR), 2)
			Replace SC6->C6_XCUSTOS With ROUND(SB1->B1_ZZVLIND * SC6->C6_QTDVEN, 2)
			Replace SC6->C6_XDESPFX With Round(SC6->C6_VALOR*(RetField('PAC',1,xFilial('PAC')+'12'+'001','PAC_VLR01')/100),2)
			Replace SC6->C6_XIRCSLL With Round(SC6->C6_VALOR*(RetField('PAC',1,xFilial('PAC')+'12'+'002','PAC_VLR01')/100),2)
			Replace SC6->C6_XMANGA  With Round(SC6->C6_VALOR*(RetField('PAC',1,xFilial('PAC')+'12'+'003','PAC_VLR01')/100),2)
			Replace SC6->C6_XMGERRO With Round(SC6->C6_VALOR*(RetField('PAC',1,xFilial('PAC')+'12'+'004','PAC_VLR01')/100),2)
			Replace SC6->C6_XMARKET With Round(SC6->C6_VALOR*(RetField('PAC',1,xFilial('PAC')+'12'+'005','PAC_VLR01')/100),2)
			Replace SC6->C6_XVLPIS  With Round(SC6->C6_VALOR*(RetField('PAC',1,xFilial('PAC')+'12'+'008','PAC_VLR01')/100),2)
			Replace SC6->C6_XVLCOFI With Round(SC6->C6_VALOR*(RetField('PAC',1,xFilial('PAC')+'12'+'009','PAC_VLR01')/100),2)
			Replace SC6->C6_XVLICMS With Round(SC6->C6_VALOR * aliqIcms, 2)
			Replace SC6->C6_XRESULT With ROUND(100 * (SC6->C6_VALOR - SC6->C6_XCUSTOS - SC6->C6_ZFRETE - SC6->C6_ZVALCOM - SC6->C6_XVLCOMG - SC6->C6_XVLCOMD - SC6->C6_XDESPFX - SC6->C6_XIRCSLL - SC6->C6_XMGERRO - SC6->C6_XMARKET - SC6->C6_XMANGA  - SC6->C6_XVERBA  - 	SC6->C6_XVLICMS - SC6->C6_XVLCOFI - SC6->C6_XVLPIS) / SC6->C6_VALOR, 2)

			Replace SC6->C6_ZTPCOM With ZB6->ZB6_TPCOMI
			Replace SC6->C6_ZBCOMIS With ZB6->ZB6_BASCOM
			Replace SC6->C6_ZPCOMIS With ZB6->ZB6_PCOMIS
			Replace SC6->C6_ZVCOMIS With ZB6->ZB6_COMISS

			//REPLACE SC6->C6_XDTFATU With dDtFat
			//Replace SC6->C6_XDTENTR With dDtEnt

			Replace SC6->C6_XREGRAC With ZB6->ZB6_XREGRA
			//Replace SC6->C6_ZBASCOM With ZB6->ZB6_BASCOM
			Replace SC6->C6_ZPCOMIS With ZB6->ZB6_PCOMIS
			Replace SC6->C6_ZVCOMIS With  ZB6->ZB6_COMISS
			
			nDescZB6 := ZB6->ZB6_DESCON
			If ZB6->ZB6_DESCON >= 100
				nDescZB6 := 99
			EndIf
			If ZB6->ZB6_DESCON <= -100
				nDescZB6 := -99
			EndIf

			Replace SC6->C6_ZZDESC With nDescZB6

			If !Empty(AllTrim(ZB5->ZB5_PEDCLI))
				Replace SC6->C6_NUMPCOM With AllTrim(ZB5->ZB5_PEDCLI)
				Replace SC6->C6_ITEMPC With _cItem
			EndIf
			
			If AllTrim(SC6->C6_ZTABELA) == "001"//  .And.  ZB6->ZB6_DESCON > 25
				lTab01 := .T.
				If ZB6->ZB6_DESCON > 25
					lDescT01 := .T.
				EndIf
			EndIf

			MsUnlock('SC6')

			//Totalizadores
			nC5Calor   += SC6->C6_VALOR
			nC5VlrBut  += SC6->C6_XVLRBRU
			nC5XCustos += SC6->C6_XCUSTOS
			nC5XvlDesc += SC6->C6_XVLDESC
			nC5ZFrete  += SC6->C6_ZFRETE
			nC5DespFx  += SC6->C6_XDESPFX
			nC5XvlIcms += SC6->C6_XVLICMS
			nC5xVlPis  += SC6->C6_XVLPIS
			nC5XVlCofi += SC6->C6_XVLCOFI
			nC5XIRCSLL += SC6->C6_XIRCSLL
			nC5XMGerro += SC6->C6_XMGERRO
			nC5XMARKET += SC6->C6_XMARKET
			nC5xVerba  += SC6->C6_XVERBA
			nC5XManga  += SC6->C6_XMANGA
			nC5ZBasCom += SC6->C6_ZBASCOM
			nC5ZValCom += SC6->C6_ZVALCOM
			nC5xVlComG += SC6->C6_XVLCOMG
			nC5XlvComd += SC6->C6_XVLCOMD
			nC5PesBru  += (SC6->C6_QTDVEN * SB1->B1_PESBRU )
			nC5Peso    += (SC6->C6_QTDVEN * SB1->B1_PESO )
			nC5Volume  += (SC6->C6_QTDVEN / SB1->B1_CONV) * If( Trim(SB1->B1_ZZADD) == '', 1, 2)
			nC5ZZCuba  += Round(SC6->C6_ZZCUBA,2)

			_cItem := Soma1(_cItem)
			Conout('[IMPPEDMB] -> Incluido Item '+AllTrim(SC6->C6_PRODUTO))
			ZB6->(dbSkip())
		EndDo

		//Ajusta Registro ZB5
		Reclock('ZB5',.F.)
		Replace ZB5->ZB5_IMPORT With '2'
		Replace ZB5->ZB5_STATUS With 'PROCESSO FINALIZADO'
		Replace ZB5->ZB5_NUM With cNumPed
		Replace ZB5->ZB5_DTEFET With Date()
		Replace ZB5->ZB5_HREFET With Time()

		MsUnlock('ZB5')

		//Finaliza totalizadores SC5
		RecLock('SC5',.F.)
		Replace SC5->C5_ZTOTPED With nC5Calor
		Replace SC5->C5_XVLRBRU With nC5VlrBut
		Replace SC5->C5_XCUSTO  With nC5XCustos
		Replace SC5->C5_XVLDESC With nC5XvlDesc
		Replace SC5->C5_XFRETE  With nC5ZFrete
		Replace SC5->C5_XDESPFX  With nC5DespFx
		Replace SC5->C5_XICMS   With nC5XvlIcms
		Replace SC5->C5_XPIS    With nC5xVlPis
		Replace SC5->C5_XCOFINS With nC5XVlCofi
		Replace SC5->C5_XIRCSLL  With nC5XIRCSLL
		Replace SC5->C5_XMGERRO With nC5XMGerro
		Replace SC5->C5_XMARKET With nC5XMARKET
		Replace SC5->C5_XVERBA  With nC5xVerba
		Replace SC5->C5_XMANGA  With nC5XManga
		Replace SC5->C5_XBASCOM With nC5ZBasCom
		Replace SC5->C5_XVLCOMI With nC5ZValCom
		Replace SC5->C5_XVLCOMG With nC5xVlComG
		Replace SC5->C5_XVLCOMD	With nC5XlvComd
		Replace SC5->C5_PBRUTO With nC5PesBru
		Replace SC5->C5_PESOL   With nC5Peso
		Replace SC5->C5_VOLUME1 With nC5Volume
		Replace SC5->C5_ZZCUBA  With nC5ZZCuba
		Replace SC5->C5_COMIS1 With ROUND((SC5->C5_XVLCOMI / SC5->C5_XBASCOM) * 100,2)
		Replace SC5->C5_ZZPFRT With SC6->C6_ZPERFRT
		Replace SC5->C5_XIMPORT With Date()
		If lImport
			SC5->C5_ZZTPOPE := "05"
		EndIf

		Replace SC5->C5_XRESULT With ROUND((SC5->C5_ZTOTPED - (SC5->C5_XFRETE+SC5->C5_XVLCOMI+SC5->C5_XVLCOMG+SC5->C5_XVLCOMD+;
				SC5->C5_XCUSTO+SC5->C5_XICMS+SC5->C5_XPIS+SC5->C5_XCOFINS+SC5->C5_XDESPFX+SC5->C5_XIRCSLL+SC5->C5_XVERBA+;
				SC5->C5_XMANGA+SC5->C5_XMGERRO+SC5->C5_XMARKET)) / C5_ZTOTPED*100,2)

		//SC5->C5_XRESULT	:= U_Manga( SC5->C5_XRESULT, SC5->C5_VEND1)
		SC5->C5_XRESULT := SC5->C5_XRESULT - SA3->A3_ZZMANGA

		Conout('[IMPPEDMB] Atualizado Pontos Pedido: '+Transform(SC5->C5_XRESULT,'@E 999.99'))

		cMsgPoli += If(!Empty(SC5->C5_ZZOBCAD),SC5->C5_ZZOBCAD+' - ','')
		//Analise de Politica de descontos...
		//nPerDesc := Round((1-(SC5->C5_ZTOTPED/SC5->C5_XVLRBRU))*100,2)

		//Analíse multi-tabela ----------------------
		lMultiTab := .F.
		aPolitica := {}
		_cAliasTab := GetNextAlias()
		_cQryTab := "SELECT COUNT(*) TABELAS FROM ( "
		_cQryTab += "SELECT DISTINCT ZB6_TABELA FROM ZB6010 WHERE ZB6_PEDEMP = '"+SC5->C5_XPEDEMP+"' AND D_E_L_E_T_ = ' ' GROUP BY ZB6_TABELA "
		_cQryTab += ") AS RESULT"
		dbUseArea(.T.,"TOPCONN",TcGenQry(,,_cQryTab),_cAliasTab,.T.,.T.)
		If (_cAliasTab)->TABELAS > 1
			lMultiTab := .T.
			aAdd(aBloq,'[MULTI-TABELA] - Pedido com mais de uma tabela')
		EndIF
		(_cAliasTab)->(dbCloseArea())
		//--------------------------------------------
		nPerDesc := CalcDesc(SC5->C5_NUM)
		If SA1->A1_XDESC > 0
			If nPerDesc > SA1->A1_XDESC
				aAdd(aBloq,'[DESCONTO EXCLUSIVO] Desconto máximo excedido. Valor Pedido: '+Transform(SC5->C5_ZTOTPED,'@E 999,999.99') + " Desconto Concedido: "+Transform(nPerDesc,'@E 99.99%'))
			EndIF
		Else
			
			Do Case

				Case SC5->C5_XEST $ 'SP/MG/RS/SC/PR'

					/*Do Case
						Case SC5->C5_ZTOTPED <= 3000 .And. nPerDesc > 10
							aAdd(aBloq,'[DESCONTO P1] Desconto máximo excedido. Valor Pedido: '+Transform(SC5->C5_ZTOTPED,'@E 999,999.99') + " Desconto Concedido: "+Transform(nPerDesc,'@E 99.99%'))
						Case SC5->C5_ZTOTPED <= 10000 .And. nPerDesc > 15
							aAdd(aBloq,'[DESCONTO P1] Desconto máximo excedido. Valor Pedido: '+Transform(SC5->C5_ZTOTPED,'@E 999,999.99') + " Desconto Concedido: "+Transform(nPerDesc,'@E 99.99%'))
						Case SC5->C5_ZTOTPED > 10000 .And. nPerDesc > 20
							aAdd(aBloq,'[DESCONTO P1] Desconto máximo excedido. Valor Pedido: '+Transform(SC5->C5_ZTOTPED,'@E 999,999.99') + " Desconto Concedido: "+Transform(nPerDesc,'@E 99.99%'))
					End Case*/
					aPolitica :=  PoliticaMB('000001',SC5->C5_ZTOTPED)

				Case SC5->C5_XEST == 'RJ'

					/*Do Case
						Case SC5->C5_ZTOTPED <= 10000 .And. nPerDesc > 10
							aAdd(aBloq,'[DESCONTO P2] Desconto máximo excedido. Valor Pedido: '+Transform(SC5->C5_ZTOTPED,'@E 999,999.99') + " Desconto Concedido: "+Transform(nPerDesc,'@E 99.99%'))
						Case SC5->C5_ZTOTPED > 10000 .And. nPerDesc > 15
							aAdd(aBloq,'[DESCONTO P2] Desconto máximo excedido. Valor Pedido: '+Transform(SC5->C5_ZTOTPED,'@E 999,999.99') + " Desconto Concedido: "+Transform(nPerDesc,'@E 99.99%'))
					End Case*/
					aPolitica :=  PoliticaMB('000002',SC5->C5_ZTOTPED)

				OtherWise

					/*Do Case
						Case SC5->C5_ZTOTPED <= 3000 .And. nPerDesc > 15
							aAdd(aBloq,'[DESCONTO P3] Desconto máximo excedido. Valor Pedido: '+Transform(SC5->C5_ZTOTPED,'@E 999,999.99') + " Desconto Concedido: "+Transform(nPerDesc,'@E 99.99%'))
						Case SC5->C5_ZTOTPED < 5000 .And. nPerDesc > 17
							aAdd(aBloq,'[DESCONTO P3] Desconto máximo excedido. Valor Pedido: '+Transform(SC5->C5_ZTOTPED,'@E 999,999.99') + " Desconto Concedido: "+Transform(nPerDesc,'@E 99.99%'))
						Case SC5->C5_ZTOTPED < 10000 .And. nPerDesc > 20
							aAdd(aBloq,'[DESCONTO P3] Desconto máximo excedido. Valor Pedido: '+Transform(SC5->C5_ZTOTPED,'@E 999,999.99') + " Desconto Concedido: "+Transform(nPerDesc,'@E 99.99%'))
						Case nPerDesc > 25
							aAdd(aBloq,'[DESCONTO P3] Desconto máximo excedido. Valor Pedido: '+Transform(SC5->C5_ZTOTPED,'@E 999,999.99') + " Desconto Concedido: "+Transform(nPerDesc,'@E 99.99%'))
					End Case*/

					aPolitica :=  PoliticaMB('000003',SC5->C5_ZTOTPED)

			EndCase
			Conout('Verificando Regras de politica....')

			aCond := Condicao(10000,SC5->C5_CONDPAG,,DataValida(Date()+1))
        	nDias := 0
			For p := 1 To Len(aCond)
            	nDias += aCond[p][1]-(DataValida(Date()+1))
        	Next p	
        	nPrazo := nDias/Len(aCond)

			If aPolitica[1] == 'ZZZZZZ'
				SC5->C5_XSITPOL := "PEDIDO NAO ENQUADRADO EM NENHUMA POLITICA..."
			Else
				SC5->C5_XPOLITC := aPolitica[1]
				If nPerDesc > aPolitica[2]
					SC5->C5_XSITPOL := "DESCONTO FORA DA POLITICA ["+aPolitica[1]+']'
					SC5->C5_XDESC   :=  If(nPerDesc > 999,0,nPerDesc)
					SC5->C5_XDESCPO := aPolitica[2]
					SC5->C5_XDSCEXT := nPerDesc - aPolitica[2]
					aAdd(aBloq,"DESCONTO FORA DA POLITICA ["+aPolitica[1]+' Desconto Pedido: '+Transform(nPerDesc,'@E 999.99')+' Desconto Politica: '+Transform(aPolitica[2],'@E 999.99')+']')
				ElseIf nPrazo > aPolitica[3]
					aAdd(aBloq,"PRAZO FORA DA POLITICA ["+aPolitica[1]+' Prazo Pedido: '+Transform(nPrazo,'@E 999')+' Prazo Politica: '+Transform(aPolitica[3],'@E 999')+']')
				Else
					SC5->C5_XSITPOL := "DESCONTO/POLITICA OK ["+aPolitica[1]+']'
					SC5->C5_XDESC :=  If(nPerDesc < 999,0,nPerDesc)
				EndIf
			EndIf

			//Tratativas adicionais...
			If AllTrim(SA1->A1_XSITCLI) == 'INATIVO'
				//aAdd(aBloq,'[CADASTRO] CLIENTE INATIVO')
				SC5->C5_XSITCLI := "CLINTE INATIVO"
			EndIf

			If AllTrim(SA1->A1_XSITCLI) == 'LEAD'
				aAdd(aBloq,'[CADASTRO] CLIENTE LEAD')
				SC5->C5_XSITCLI := "CLIENTE LEAD"
				lLead := .T.
			EndIf

			If SA1->A1_MSBLQL == '1'
				//aAdd(aBloq,'[CADASTRO] CLIENTE BLOQUEADO')
				SC5->C5_XSITCLI := "CLIENTE BLOQUEADO"
			EndIf

		EndIf

		If DA0->DA0_FRTINT != '5' .AND. DA0->DA0_FRTINT != SC5->C5_FRETEMB
			aAdd(aBloq,'[FRETE] Frete divergente com Tabela de preço' )
		EndIf

		//-------------- INPUT DE INFORMACOES PARA O PORTAL----------
		Conout('[IMPPEDMB] Atualiza informacoes de entrada para o portal')
		SC5->C5_XSTATUS := '0'
		SC5->C5_XSTSOBS := 'Abertura de pedido'
		SC5->C5_XSTSDIA := SC5->C5_EMISSAO
		//-----------------------------------------------------------


		//Tratativa para comissão especifica vendedores

		/*
		LB 13 - 5% 
		LB 14 - 6% 
		LB 15 e acima - 7%
		*/
		If Trim(SC5->C5_VEND1) == '133' .Or. Trim(SC5->C5_VEND1)=='167' .Or. Trim(SC5->C5_VEND1) == '739'
			Do Case
				Case SC5->C5_XRESULT <=13 
					SC5->C5_COMIS1 := 5
				Case int(SC5->C5_XRESULT) == 14
					SC5->C5_COMIS1 := 6
				Case Int(SC5->C5_XRESULT)>=15 
					SC5->C5_COMIS1 := 7
			EndCase
		EndIf
		/*C5_COMIS1 = CASE WHEN CAST(C5_XRESULT AS INTEGER) <=13 THEN 5 
		WHEN CAST(C5_XRESULT AS int) =14 THEN 6
		WHEN CAST(C5_XRESULT AS int) >= 15 THEN 7 END
		WHERE C5_VEND1 in('133','167','739') 
		*/

		SC5->(MsUnlock())

		//Recalculo Comissoes MB
		U_MbCalComis()

		//Analise de consistencia feirinhas
		If Len(aItFeira) > 0
			//Identifica Multpilos...
			//aAdd(aItFeira, { ZB6->ZB6_TABELA, ZB6->ZB6_COD, ZB6->ZB6_QTDVEN, DA1->DA1_QTDFEI, round((ZB6->ZB6_QTDVEN / DA1->DA1_QTDFEI),2) } )
			
			//Ordenando por ordem de tabela crescente.
			ASORT(aItFeira, , , { | x,y | x[1] < y[1] } )
			cTabsf    := ''
			cLogFeira := ''
			aTabFeira := {}
			nQtdF     := 0
			
			For t := 1 To len(aItFeira)
				nPosTF := aScan(aTabFeira,aItFeira[t][1])
				If nPosTf == 0
					aAdd(aTabFeira,aItFeira[t][1])
					cTabsf += aItFeira[t][1]+'/'
				EndIf
			Next t
			//aAdd(aItFeira, { ZB6->ZB6_TABELA, ZB6->ZB6_COD, ZB6->ZB6_QTDVEN, DA1->DA1_QTDFEI, round((ZB6->ZB6_QTDVEN / DA1->DA1_QTDFEI),2) } )
			//Analise Individual por tabela
			For ntab := 1 To Len(aTabFeira)
				
				aTabAnalise := {}
				nMultpl := 0
				For nItFeira := 1 To Len(aItFeira)
					If aItFeira[nItFeira][1] == aTabFeira[nTab]
						aAdd(aTabAnalise,aItFeira[nItFeira])
					EndIf
				Next nItFeira

				//Defini o múltiplo Maior na primeira ocorrência.
				ASORT(aTabAnalise, , , { | x,y | x[5] > y[5] } )
				cLogFeira += '---------- ANALISE FEIRINHA '+aTabFeira[NTab]+' -------------'+Chr(13)+Chr(10)
				For nIt := 1 To Len(aTabAnalise)
					If aTabAnalise[nIt][5] != Int(aTabAnalise[nIt][5])
						cLogFeira += '------ Item '+aTabAnalise[nit][2]+' Vendido com multiplo fora do padrão. Utilizar multiplos de: '+Transform(aTabAnalise[nIt][4],'@E 9,999')+Chr(13)+Chr(10)
					ElseIf nMultpl == 0
						nMultpl := aTabAnalise[nIt][5]	
						cLogFeira += '---------- Definido padrão multiplo '+Transform(nMultpl,'@E 9,999')+' para Feirinha '+aTabAnalise[nit][1]+' ------'+Chr(13)+Chr(10)
					EndIf

					If nMultpl > 0
						If aTabAnalise[nIt][5] != nMultpl
							cLogFeira += 'Item '+Trim(aTabAnalise[nIt][2])+' Vendido '+Transform(aTabAnalise[nIt][5],'@E 9,999')+' Kits - Diferente do Padrao no pedido: '+Transform(nMultpl,'@E 9,999')+' Kits'+Chr(13)+Chr(10)
						EndIf
					EndIf

				Next nIt

				//Verifica existencia dos itens na Feirinha...
				dbSelectArea('DA1')
				dbSetOrder(1)
				dbGoTop()
				dbSeek(xFilial('DA1')+aTabFeira[nTab])
				While !DA1->(Eof()) .And. DA1->DA1_CODTAB == aTabFeira[nTab]
					nPosIt := aScan(aTabAnalise,{|x| Trim(x[2]) == Trim(DA1->DA1_CODPRO)})
					If nPosIt == 0
						cLogFeira += 'Item '+Trim(DA1->DA1_CODPRO)+' Não Encontrado no Pedido.'+chr(13)+Chr(10)		
					EndIf
					DA1->(dbSkip())
				EndDo

			Next nTab

			//------------------------------
			If !Empty(cLogFeira)
				aAdd(aBloq,'|PEDIDO COM TABELA FEIRINHA ')
				dbSelectArea('ZB9')
				RecLock('ZB9',.T.)
				Replace ZB9->ZB9_FILIAL With xFilial('ZB9')
				Replace ZB9->ZB9_PEDIDO With SC5->C5_NUM
				Replace ZB9->ZB9_TABELA With cTabsf
				Replace ZB9->ZB9_LOG With cLogFeira
				//Replace ZB9->ZB9_QUANT With nQtdF
				MsUnlock('ZB9')
			EndIf
		EndIf
		//

		//Gera Log na Tabela ZB8-------------------------
		dbSelectArea('ZB8')
		RecLock('ZB8',.T.)
		Replace ZB8->ZB8_FILIAL With xFilial('ZB8')
		Replace ZB8->ZB8_NUM With SC5->C5_NUM
		Replace ZB8->ZB8_DATA With Date()
		Replace ZB8->ZB8_HORA With Time()
		Replace ZB8->ZB8_RESPONS With "INTEGRADOR"
		Replace ZB8->ZB8_MSG With "Pedido Integrado via sistema. (Origem Guarani)"
		MsUnlock('ZB8')
		//----------------------------------------------
		If Len(aBloq)> 0
			cMsgBlq := ''
			For b := 1 To Len(aBloq)
				cMsgBlq += aBloq[b]+', '
			Next b
			dbSelectArea('ZB8')
			RecLock('ZB8',.T.)
			Replace ZB8->ZB8_FILIAL With xFilial('ZB8')
			Replace ZB8->ZB8_NUM With SC5->C5_NUM
			Replace ZB8->ZB8_DATA With Date()
			Replace ZB8->ZB8_HORA With Time()
			Replace ZB8->ZB8_RESPONS With "INTEGRADOR"
			Replace ZB8->ZB8_MSG With 'Bloqueios: '+cMsgBlq
			MsUnlock('ZB8')
			/*Do Case
				Case 'INATIVO' $ cMsgBlq
					Replace ZB8_DEST With '11'
					RecLock('SC5',.F.)
					Replace SC5->C5_ZSTATUS With '11'
					Replace SC5->C5_ZMENSTA With cMsgBlq
					MsUnlock('SC5')
				Case 'LEAD' $ cMsgBlq
					Replace ZB8_DEST With '10'
					RecLock('SC5',.F.)
					Replace SC5->C5_ZSTATUS With '10'
					Replace SC5->C5_ZMENSTA With cMsgBlq
					MsUnlock('SC5')
				Case 'BLOQUEADO' $ cMsgBlq
					Replace ZB8_DEST With '12'
					RecLock('SC5',.F.)
					Replace SC5->C5_ZSTATUS With '12'
					Replace SC5->C5_ZMENSTA With cMsgBlq
					MsUnlock('SC5')
				Case 'DESCONTO' $ cMsgBlq .Or. 'FRETE' $ cMsgBlq .Or. 'TABELA FEIRINHA' $ cMsgBlq .Or. lMultiTab
					Replace ZB8_DEST With '30'
					RecLock('SC5',.F.)
					Replace SC5->C5_ZSTATUS With '30'
					Replace SC5->C5_ZMENSTA With cMsgBlq
					MsUnlock('SC5')
			End Case*/
			
		EndIf
		
		dbSelectArea('ZB8')
		RecLock('ZB8',.T.)
		Replace ZB8->ZB8_FILIAL With xFilial('ZB8')
		Replace ZB8->ZB8_NUM With SC5->C5_NUM
		Replace ZB8->ZB8_DATA With Date()
		Replace ZB8->ZB8_HORA With Time()
		Replace ZB8->ZB8_RESPONS With "INTEGRADOR"
		Replace ZB8->ZB8_MSG With "PEDIDO INTEGRADO AGUARDANDO FLUXO INTERNO"
		Replace ZB8->ZB8_DEST With '10'
		MsUnlock('ZB8')
		
		RecLock('SC5',.F.)
		Replace SC5->C5_ZSTATUS With '10'
		Replace SC5->C5_ZMENSTA With 'PEDIDO AGUARDANDO APROVACAO'
		MsUnlock('SC5')

		if AllTrim(SC5->C5_VEND1) == '133' .Or. AllTrim(SC5->C5_VEND1) == '315' //Vendedores com analise de pontuacao minima.
			Conout('Verificacao de pontos...')
			If (SC5->C5_XRESULT < 13 .And. lTab01) .Or. ( lTab01 .And. lDescT01 )
				Conout('Gerando Bloqueio por pontos...')
				RecLock('SC5',.F.)		
				Replace SC5->C5_BLQ With '1'
				Replace SC5->C5_ZSTATUS With '90'
				MsUnlock('SC5')
				
				dbSelectArea('ZB8')
				RecLock('ZB8',.T.)
				Replace ZB8->ZB8_FILIAL With xFilial('ZB8')
				Replace ZB8->ZB8_NUM With SC5->C5_NUM
				Replace ZB8->ZB8_DATA With Date()
				Replace ZB8->ZB8_HORA With Time()
				Replace ZB8->ZB8_RESPONS With "INTEGRADOR"
				Replace ZB8->ZB8_MSG With "PEDIDO BLOQUEADO POR LB MINIMA"
				Replace ZB8->ZB8_DEST With '90'
				MsUnlock('ZB8')
			EndIf
		EndIf

		//Para Vendedores "Fixos", porem com desconto superior a 25%
		If SA3->A3_GRPREP == "      " .And. !( AllTrim(SC5->C5_VEND1) $ "133/315" )  .And. lDescT01

				Conout('Gerando Bloqueio por desconto...')
				RecLock('SC5',.F.)		
				Replace SC5->C5_BLQ With '1'
				Replace SC5->C5_ZSTATUS With '90'
				MsUnlock('SC5')
				
				dbSelectArea('ZB8')
				RecLock('ZB8',.T.)
				Replace ZB8->ZB8_FILIAL With xFilial('ZB8')
				Replace ZB8->ZB8_NUM With SC5->C5_NUM
				Replace ZB8->ZB8_DATA With Date()
				Replace ZB8->ZB8_HORA With Time()
				Replace ZB8->ZB8_RESPONS With "INTEGRADOR"
				Replace ZB8->ZB8_MSG With "PEDIDO BLOQUEADO POR DESCONTO ACIMA DE 25%"
				Replace ZB8->ZB8_DEST With '90'
				MsUnlock('ZB8')

		EndIf

		LBLQPLT :=  .F. 

        /*if ((( alltrim(SC5->C5_VEND2)) $ ("970/979/980/989")) .or. (( alltrim(SC5->C5_VEND3)) $ ("970/979/980/989"))) .and. NPERDESC > 30
            CONOUT("Gerando Bloqueio por desconto Politica 2023")
            RECLOCK("SC5", .F. )
            SC5->C5_BLQ := "1"
            SC5->C5_ZSTATUS := "90"
            MSUNLOCK("SC5")

            dbselectarea("ZB8")
            RECLOCK("ZB8", .T. )
            ZB8->ZB8_FILIAL := XFILIAL("ZB8")
            ZB8->ZB8_NUM := SC5->C5_NUM
            ZB8->ZB8_DATA := DATE()
            ZB8->ZB8_HORA := TIME()
            ZB8->ZB8_RESPONS := "INTEGRADOR"
            ZB8->ZB8_MSG := "PEDIDO BLOQUEADO POR DESCONTO ACIMA DE 30%"
            ZB8->ZB8_DEST := "90"
            MSUNLOCK("ZB8")
            LBLQPLT :=  .T. 
            CMAILSUP := ";grvmg@plasticosmb.com.br;grvsp@plasticosmb.com.br;grvsul@plasticosmb.com.br;dir02@plasticosmb.com.br"
        endif

        if ((( alltrim(SC5->C5_VEND2)) $ ("981/982")) .or. (( alltrim(SC5->C5_VEND3)) $ ("981/982"))) .and. NPERDESC > 20
            CONOUT("Gerando Bloqueio por desconto Politica 2023")
            RECLOCK("SC5", .F. )
            SC5->C5_BLQ := "1"
            SC5->C5_ZSTATUS := "90"
            MSUNLOCK("SC5")

            dbselectarea("ZB8")
            RECLOCK("ZB8", .T. )
            ZB8->ZB8_FILIAL := XFILIAL("ZB8")
            ZB8->ZB8_NUM := SC5->C5_NUM
            ZB8->ZB8_DATA := DATE()
            ZB8->ZB8_HORA := TIME()
            ZB8->ZB8_RESPONS := "INTEGRADOR"
            ZB8->ZB8_MSG := "PEDIDO BLOQUEADO POR DESCONTO ACIMA DE 20%"
            ZB8->ZB8_DEST := "90"
            MSUNLOCK("ZB8")
            LBLQPLT :=  .T. 
            CMAILSUP := ";grvne@plasticosnb.com.br;grvsp@plasticosmb.com.br"
        endif
		*/
		//Tratamento ordem de compra caso cliente necessite de informação....
		If Empty(SC5->C5_MENNOTA) .And. SA1->A1_XPREDIO =="S"
			Conout('[IMPPEDMB] [Pedido '+SC5->C5_NUM+'] Cliente com ordem de compra obrigatorio')
		    dbselectarea("ZB8")
            RECLOCK("ZB8", .T. )
            ZB8->ZB8_FILIAL := XFILIAL("ZB8")
            ZB8->ZB8_NUM := SC5->C5_NUM
            ZB8->ZB8_DATA := DATE()
            ZB8->ZB8_HORA := TIME()
            ZB8->ZB8_RESPONS := "INTEGRADOR"
            ZB8->ZB8_MSG := "CLIENTE COM ORDEM DE COMPRA OBRIGATORIO, VALIDAR COM VENDEDOR (INFORMACAO NAO ENVIADA NO PEDIDO)"
            MSUNLOCK("ZB8")
		EndIf
		
		DBCommitAll()
		Conout('[IMPPEDMB] - PEDIDO IMPORTADO --> '+ SC5->C5_NUM)
		//If !Upper(AllTrim(GetEnvServer()))=="GUARANIDEV"
			Conout('[IMPPEDMB] - GERANDO COPIA DE PEDIDO...'+SC5->C5_NUM)
			cPdf := U_MBRFAT01('GUARANI')
			Conout('[IMPPEDMB] - Gerado arquivo '+cPdf)
			Sleep(100)
			MbMailPv(cPdf)
		//EndIf
		
		Conout('[IMPPEDMB] - PROCESSO FINALIZADO ' + SC5->C5_NUM)
		Conout('[IMPPEDMB ]-------------------FINAL------------------')

		If GetNewPar("MB_AUTOFIL",.F.)
			fMbFiltros()
		EndIf

		//Filtros 2023
		If lLead
		    RECLOCK("SC5", .F. )
            SC5->C5_ZSTATUS := "01"
            MSUNLOCK("SC5")
			RECLOCK("ZB8", .T. )
            ZB8->ZB8_FILIAL := XFILIAL("ZB8")
            ZB8->ZB8_NUM := SC5->C5_NUM
            ZB8->ZB8_DATA := DATE()
            ZB8->ZB8_HORA := TIME()
            ZB8->ZB8_RESPONS := "INTEGRADOR"
            ZB8->ZB8_MSG := "PEDIDO ENVIADO AO ESTAGIO 01 (CLIENTE LEAD)"
            ZB8->ZB8_DEST := "01"
            MSUNLOCK("ZB8")
		EndIf
		U_GrvZZ5(SC5->C5_NUM)

	EndIf
	ZB5->(dbSkip())
	DBCommitAll()

EndDo

Return()

static function arqTrab(xcTipo)
	local xcQuery		:=	''
	local xcR			:=	Char(13) + Char(10)

	If xcTipo == 'pedidos'
		conout('[IMPCLIMB] - Iniciando query para integracao.')
		xcQuery := "select REPLACE(REPLACE(REPLACE(HPC_CNPJCLIENTE, '.', ''), '/', ''), '-', '') CNPJ ,HPC_CODCONDPGTO CONDPG,HPC_CODIGOCLIENTE CODCLI,"
		xcQuery += "HPC_OBS_INTERNA OBSINT, HPC_OBSERVACAOFAT OBSFAT, HPC_DTBASEFATURAMENTO XDTFAT, HPC_DTPREVISTAENTREGA XDTENT, "
		xcQuery += "CASE WHEN HPC_PRZ1 < 2000 "
		xCQuery += "THEN RTRIM(CAST(HPC_PRZ1 AS CHAR))+'/'+RTRIM(CAST(HPC_PRZ2 aS CHAR))+'/'+RTRIM(CAST(HPC_PRZ3 AS CHAR))+'/'+RTRIM(CAST(HPC_PRZ4 AS CHAR))+'/'+RTRIM(CAST(HPC_PRZ5 AS CHAR))+'/'+RTRIM(CAST(HPC_PRZ6 AS CHAR))+'/'+RTRIM(CAST(HPC_PRZ7 AS CHAR))+'/'+RTRIM(CAST(HPC_PRZ8 AS CHAR))+'/'+RTRIM(CAST(HPC_PRZ9 AS CHAR))+'/'+RTRIM(CAST(HPC_PRZ10 AS CHAR))+'/'+RTRIM(CAST(HPC_PRZ11 AS CHAR))+'/'+RTRIM(CAST(HPC_PRZ12 AS CHAR)) "
		xcQuery += " ELSE ' '  "
		xcQuery += "END PRAZO, "
		xcQuery += "* from AND_HISTPEDCAB "
		
		If Upper(GetEnvServer())=="WHEBER"
			xcQuery += xCr+ "where HPC_NUMPEDIDOEMP IN('221106213905966') "
			Conout('[IMPPEDMB] - AMBIENTE HOMOLOGACAO/DEV')
		Else
			xcQuery += xCr+ "WHERE HPC_IMPORTADO IS NULL "
			xcQuery += xCr+ "AND NOT EXISTS( "
			xcQuery += xCr+ "SELECT * FROM SC5010 SC5 "
			xcQuery += xCr+ "WHERE C5_FILIAL = '01' "
			xcQuery += xCr+ "AND C5_XPEDEMP = HPC_NUMPEDIDOEMP "
			xcQuery += xCr+ "AND SC5.D_E_L_E_T_= ' ' "
			xcQuery += xCr+ ")"
			Conout('[IMPPEDMB] - AMBIENTE PRODUCAO')
			sleep(1600)
		EndIf


		MemoWrite("\sql\Pedidos Nao Importados ainda.SQL",xcQuery)

		if select("PEDIDO") > 0
			PEDIDO->(dbclosearea())
		endif

		TcQuery StrTran(xcQuery,xcR,"") New Alias PEDIDO
	EndIf

	If xcTipo == 'impPedidos'

		xcQuery := xcR + 	"SELECT "
		xcQuery += xcR + 	"	* "
		xcQuery += xcR + 	"FROM "
		xcQuery += xcR + 	"	guaraniIntegraPedidosCabec "
		xcQuery += xcR + 	"WHERE "
		xcQuery += xcR + 	"	ZB5_OK = '" + _cMarca + "' "

		MemoWrite("\sql\GUARANI guaraniIntegraPedidosCabec.SQL",xcQuery)

		if select("ZB5I") > 0
			ZB5I->(dbclosearea())
		endif

		TcQuery StrTran(xcQuery,xcR,"") New Alias ZB5I

	EndIf

	If xcTipo =="clientes"
		xcQuery := "SELECT * FROM (SELECT DISTINCT "
		xcQuery += xcR + 	"A.CLI_CODIGOCLIENTE AS CODGUARANI,
		xcQuery += xcR + 	"RTRIM(REPLACE(REPLACE(REPLACE(REPLACE(A.CLI_RAZAOSOCIAL, '''', ''), '&', 'E'), '', ''), 'Á', 'A')) AS NOME,"
		xcQuery += xcR + 	"A.CLI_PESSOA AS PESSOA, "
		xcQuery += xcR + 	"RTRIM(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(A.CLI_NOMEFANTASIA, '`', ''), '''', ''), '&', 'E'), '', ''), 'Á', 'A')) AS FANTASIA, "
		xcQuery += xcR + 	"RTRIM(A.CLI_ENDERECO) AS ENDERECO, "
		xcQuery += xcR + 	"A.CLI_NUMERO AS NUMERO, "
		xcQuery += xcR +    "A.CLI_DATACADASTRO DTCAD, "
		xcQuery += xcR + 	"B.CC2_CODMUN AS CODMUN, "
		xcQuery += xcR + 	"B.CC2_MUN AS CIDADE, "
		xcQuery += xcR + 	"B.CC2_XNUMUF AS CODEST, "
		xcQuery += xcr +    "A.CLI_IMPORTADO AS IMPORTADO, "
		xcQuery += xcR + 	"B.CC2_EST AS EST, "
		xcQuery += xcr +    "A.CLI_EMAILSECUNDARIO AS MAILSEC, "
		xcQuery += xcr +    "A.CLI_EMAILNF AS MAILNF, "
		xcQuery += xcR + 	"CASE WHEN CC2_EST <> 'EX' THEN '105' ELSE '' END AS PAIS, CASE WHEN CC2_EST <> 'EX' THEN '1' ELSE '2' END AS PAISORIGEM, "
		xcQuery += xcR + 	"LEFT(A.CLI_BAIRRO, 30) AS BAIRRO, A.CLI_CEP AS CEP, "
		xcQuery += xcR + 	"LEFT(A.CLI_COMPLEMENTO, 50) AS COMPLEMENTO, "
		xcQuery += xcR + 	"RTRIM(CONVERT(VARCHAR(20), REPLACE(REPLACE(REPLACE(A.CLI_CGCCPF, '.', ''), '/', ''), '-', ''))) AS CGCCPF, "
		xcQuery += xcR + 	"CASE WHEN CLI_PESSOA = 'F' THEN 'ISENTO' ELSE CASE WHEN CLI_INSCRESTADUAL IN ('isento', 'isenta') THEN 'ISENTO' ELSE CLI_INSCRESTADUAL END END AS INSCR, "
		xcQuery += xcR + 	"CASE WHEN CLI_INSCRESTADUAL = '' THEN '1' ELSE '2' END AS CONTNAC, LEFT(RTRIM(A.CLI_EMAIL), 256) AS EMAIL, '0' + LEFT(REPLACE(REPLACE(A.CLI_TELEFONE, '(', ''), ')', ''), 2) AS DDD, "
		xcQuery += xcR + 	"RIGHT(REPLACE(REPLACE(REPLACE(A.CLI_TELEFONE, '(', ''), ')', ''), '-', ''), 9) AS TEL, A.CLI_REPRESENTANTE, A.CLI_REPRESENTANTE AS RC, A.CLI_CODREGIAO AS REGIAO, "
		xcQuery += xcR + 	"A.CLI_CODRAMO AS RAMO, CASE WHEN CLI_TIPOPESSOA = 'R' THEN 'R' WHEN CLI_TIPOPESSOA = 'C' THEN 'F' WHEN CLI_TIPOPESSOA = 'F' THEN 'F' ELSE 'R' END AS TIPOCLI, "
		xcQuery += xcR + 	"LEFT(RTRIM(A.CLI_TRANSPORTADORA), 6) AS TRANSP, A.CLI_OBSGERAL AS OBSGERAL, A.CLI_PREDIOPROPRIO AS PREDIO, A.CLI_POSSUIREDE AS REDE, A.CLI_NUMEROLOJAS AS LOJAS, " 
		xcQuery += xcR + 	"A.CLI_NUMEROCHECKOUTS AS XCOUTS, A.CLI_QTDEFUNCIONARIOS AS FUNCS "
		xcQuery += xcR + 	"FROM         dbo.AND_CLIENTES AS A LEFT OUTER JOIN "
		xcQuery += xcR + 	"dbo.CC2010 AS B ON B.CC2_CODMUN = SUBSTRING(RTRIM(CONVERT(VARCHAR(10), A.CLI_CODIGOMUNICIPIO)), 3, 5) AND B.CC2_XNUMUF = SUBSTRING(RTRIM(CONVERT(VARCHAR(10), "
		xcQuery += xcR + 	"A.CLI_CODIGOMUNICIPIO)), 1, 2) AND B.D_E_L_E_T_ = ' ' AND B.CC2_FILIAL = '  ' "
		xcQuery += xcr +    " ) AS RESULT "
        xcQuery += xcr +    " WHERE RC IN('444','888') AND IMPORTADO = 'N' "

		MemoWrite("\sql\GUARANI ImportaClientes.SQL",xcQuery)

		if select("CLIENTEIMP") > 0
			CLIENTEIMP->(dbclosearea())
		endif

		TcQuery StrTran(xcQuery,xcR,"") New Alias CLIENTEIMP

	EndIf

return

User Function VerPvGrn()

Local cLinok 	:= ".T."
Local cTudook 	:= "Allwaystrue"
Local nOpce 	:= 2 	//define modo de alteração para a enchoice
Local nOpcg 	:= 2 	//define modo de alteração para o grid
Local cFieldok 	:= "Allwaystrue"
Local lRet 		:= .T.
Local cMensagem := ""
Local lVirtual  := .T. 	//Mostra campos virtuais se houver
Local nFreeze	:= 0
Local nAlturaEnc:= 300	//Altura da Enchoice
Private cAlias1 	 := "ZB5"
Private cAlias2 	 := "ZB6"
Private cCadastro	 := "Pedido Integracão Guarani"	
Private aCols 		 := {}
Private aHeader 	 := {}
Private aCpoEnchoice := {}
Private aAltEnchoice := {}

//SetKey(VK_F8, { || VerPosProd() } )
aButton := {}
//Aadd(aButton , { 'BITMAP', { || VerCliPos() }, OemtoAnsi('Posicao Cliente')})
//Aadd(aButton , { 'BITMAP', { || VerPosProd() }, OemtoAnsi('Posicao Produto')})
//Aadd(aButton,  { 'BitMap', { || VerDoc() },'Documentos' })
RegToMemory("ZB5",.F.)
RegToMemory("ZB6",.F.)
DefineCabec()
DefineaCols(3)
Modelo3(cCadastro,cAlias1,cAlias2,aCpoEnchoice,cLinok,cTudook,nOpce,nOpcg,cFieldok,lVirtual,,aAltenchoice,nFreeze,aButton,,nAlturaEnc)
aCols := {}
SetKey(VK_F8, { || Nil } )

Return()

Static function DefineaCols(nOpc)

Local nQtdcpo 	:= 0
Local i			:= 0
Local nCols 	:= 0
nQtdcpo 		:= len(aHeader)
aCols			:= {}
dbselectarea(cAlias2)
dbsetorder(1)
If nOpc == 0

	dbseek(xfilial(cAlias2)+SC5->C5_NUM)
	while .not. eof() .and. (cAlias2)->C6_FILIAL == xfilial(cAlias2) .And. (cAlias2)->C6_NUM==SC5->C5_NUM
		aAdd(aCols,array(nQtdcpo+1))
		nCols++
		for i:= 1 to nQtdcpo
			if aHeader[i,10] != "V"
				aCols[nCols,i] := Fieldget(Fieldpos(aHeader[i,2]))
			else
				aCols[nCols,i] := Criavar(aHeader[i,2],.T.)
			endif
		next i
		aCols[nCols,nQtdcpo+1] := .F.
		dbselectarea(cAlias2)
		dbskip()
	enddo

Else
	dbseek(xfilial(cAlias2)+(cAlias1)->ZB5_PEDEMP)
	while .not. eof() .and. (cAlias2)->ZB6_FILIAL == xfilial(cAlias2) .And. (cAlias2)->ZB6_PEDEMP==(cAlias1)->ZB5_PEDEMP
		aAdd(aCols,array(nQtdcpo+1))
    	nCols++
		for i:= 1 to nQtdcpo
			if aHeader[i,10] != "V"
        		aCols[nCols,i] := Fieldget(Fieldpos(aHeader[i,2]))
			else
            	aCols[nCols,i] := Criavar(aHeader[i,2],.T.)
			endif
		next i
    	aCols[nCols,nQtdcpo+1] := .F.
    	dbselectarea(cAlias2)
    	dbskip()
	enddo
EndIf
Return

Static Function DefineCabec()
    Local aSC6		:= {}//{"C6_ITEM","C6_ITEMPC","C6_NUMPCOM","C6_PRODUTO","C6_DESCRI","C6_ENTREG","C6_ZZENTFA","C6_QTDVEN","C6_UNSVEN","C6_QTDLIB","C6_PRCVEN","C6_PRUNIT","C6_VALOR","C6_VALDESC","C6_DESCONT","C6_TES","C6_CF","C6_IDENTB6","C6_CONTRAT","C6_ITEMCON","C6_LOTECTL","C6_NUMLOTE","C6_ENTREG","C6_ITEMED","C6_BLQ"}
    Local aZZK := {}
    Local nUsado
    aHeader		:= {}
    aCpoEnchoice:= {}
 
    nUsado:=0
    
    //Monta a enchoice
    DbSelectArea("SX3")
    SX3->(DbSetOrder(1))
    dbseek(cAlias1)
	while SX3->(!eof()) .AND. X3_ARQUIVO == cAlias1
		IF X3USO(X3_USADO) .AND. CNIVEL >= X3_NIVEL
            AADD(ACPOENCHOICE,X3_CAMPO)
            aAdd(aAltEnchoice,X3_CAMPO)
		endif
        dbskip()
	enddo

    //Monta a enchoice
    DbSelectArea("SX3")
    SX3->(DbSetOrder(1))
    dbseek(cAlias2)
	while SX3->(!eof()) .AND. X3_ARQUIVO == cAlias2
		IF X3USO(X3_USADO) .AND. CNIVEL >= X3_NIVEL //.And. X3_CAMPO !='ZZK_PROTOC'
            aAdd(aZZK, X3_CAMPO)
		endif
        dbskip()
	enddo
    //Monta o aHeader do grid conforme os campos definidos no array aSC6 (apenas os campos que deseja)
    //Caso contrário, se quiser todos os campos é necessário trocar o "For" por While, para que este faça a leitura de toda a tabela
    DbSelectArea("SX3")
    SX3->(DbSetOrder(2))
    aHeader:={}
	For nX := 1 to Len(aZZK)
		If SX3->(DbSeek(aZZK[nX]))
			If X3USO(X3_USADO).And.cNivel>=X3_NIVEL
                nUsado:=nUsado+1
                Aadd(aHeader, {TRIM(X3_TITULO), X3_CAMPO , X3_PICTURE, X3_TAMANHO, X3_DECIMAL,X3_VALID, X3_USADO  , X3_TIPO   , X3_ARQUIVO, X3_CONTEXT})
			Endif
		Endif
	Next nX

Return


User Function VerPvPRT()

   
Local cLinok 	:= ".T."
Local cTudook 	:= "Allwaystrue"
Local nOpce 	:= 2 	//define modo de alteração para a enchoice
Local nOpcg 	:= 2 	//define modo de alteração para o grid
Local cFieldok 	:= "Allwaystrue"
Local lRet 		:= .T.
Local cMensagem := ""
Local lVirtual  := .T. 	//Mostra campos virtuais se houver
Local nFreeze	:= 0
Local nAlturaEnc:= 300	//Altura da Enchoice
Private cAlias1 	 := "SC5"
Private cAlias2 	 := "SC6"
Private cCadastro	 := "Pedido Totvs"	
Private aCols 		 := {}
Private aHeader 	 := {}
Private aCpoEnchoice := {}
Private aAltEnchoice := {}
Private Inclui := .F.
Private Altera := .F.
//SetKey(VK_F8, { || VerPosProd() } )
aButton := {}
If Upper(FunName()) =='MBGRN001'
	If Empty(ZB5->ZB5_NUM)
		MsgInfo('Pedido não importado.')
		Return(.f.)
	Else
		dbSelectArea('SC5')
		dbSetOrder(1)
		dbSeek(ZB5->ZB5_FILIAL+ZB5->ZB5_NUM)
	EndIF
EndIf

//Aadd(aButton , { 'BITMAP', { || VerCliPos() }, OemtoAnsi('Posicao Cliente')})
//Aadd(aButton , { 'BITMAP', { || VerPosProd() }, OemtoAnsi('Posicao Produto')})
//Aadd(aButton,  { 'BitMap', { || VerDoc() },'Documentos' })
RegToMemory("SC5",.F.)
RegToMemory("SC6",.F.)
DefineCabec()
DefineaCols(0)
Modelo3(cCadastro,cAlias1,cAlias2,aCpoEnchoice,cLinok,cTudook,nOpce,nOpcg,cFieldok,lVirtual,,aAltenchoice,nFreeze,aButton,,nAlturaEnc)
aCols := {}
SetKey(VK_F8, { || Nil } )

Return() 

//inicia o processo de pedidos
static function xfPedido()

local xcCondPag		:=	''
local xi			:=	0
local estadosIcm	:=	{'AC', 0.07, 'AL', 0.07, 'AM', 0.07, 'AP', 0.07, 'BA', 0.07, 'CE', 0.07, 'DF', 0.07, 'ES', 0.07, 'EX', 0.07, 'GO', 0.07, 'MA', 0.07, 'MG', 0.12, 'MS', 0.07, 'MT', 0.07, 'PA', 0.07, 'PB', 0.07, 'PE', 0.07, 'PI', 0.07, 'PR', 0.12, 'RJ', 0.12, 'RN', 0.07, 'RO', 0.07, 'RR', 0.07, 'RS', 0.12, 'SC', 0.12, 'SE', 0.07, 'SP', 0.18, 'TO', 0.07}
Local aArea := GetArea()

//verifincar se o cabeçalho está preenchido
pricVari := SC5->C5_TPFRETE
/*
Atribuindo valores ï¿½s Variï¿½veis
*/
codCliente	:=	SC5->C5_CLIENTE
lojaCliente	:=	SC5->C5_LOJACLI
codVend		:=	AllTrim(SC5->C5_VEND1)
codSuper	:=	AllTrim(SC5->C5_VEND2)
codGeren	:=	AllTrim(SC5->C5_VEND3)
xcCondPag	:=	SC5->C5_CONDPAG
xcTipoOper	:=	SC5->C5_ZZTPOPE
xcFreteMB	:=	SC5->C5_FRETEMB
xcCalcFrt	:=	SC5->C5_ZCALFRT
xcTabela	:=	SC6->C6_ZTABELA
xcProduto	:=	SC6->C6_PRODUTO
xcTpFrete	:=	iif(xcFreteMB $ '1|2','C','F')
xfPosic() //posicionando as tabelas
xcSitll 		:=	SA1->A1_ZZSITLL
xnComis1		:=	SA1->A1_COMIS
estadoUf		:=	SA1->A1_EST

//Aliquotas
for xi := 1 to len(estadosIcm)
	if estadoUf == estadosIcm[xi]
		aliqIcms := estadosIcm[xi + 1]
		aliqPis := 0.0165
		aliqCof := 0.076
	endif
	xi++
next

/*
	if xcPar $ 'P|Q|V'
	
	xfPreco() //calcula os preï¿½os iniciais
	xfCustos() // Calcula os custos do pedido
	xfResult() // cï¿½lculo dos resultados
	xfAtuVal()	//Atualizaï¿½ï¿½o dos valores no cabec

	endif

	If xcPar == "REFAZ"
		For x := 1 To Len(aCols)
		n := x
		IncProc('Atualizando item '+ Str(x))
		xfPreco() //calcula os preï¿½os iniciais
		xfCustos() // Calcula os custos do pedido
		xfResult() // cï¿½lculo dos resultados
		GetDRefresh()
		Next x
		XfAtuVal()
		n:= nAnt
	EndIf*/
		xfPreco()
		RestArea(aArea)
Return

//calculando os preï¿½os do item de pedido
static function xfPreco()
	local xnDesc		:=	SC5->C5_ZZDESCO
	local xnPercJur		:=	SC5->C5_XPERJUR
	local xnValJur		:=	0
	local vlrTotal		:=	0
	local vlrTabela		:=	0
	local vlrFrete		:=	0
	local vlrBruto		:=	0
	local xnQtdeProd	:=	0
	local percDescon	:=	0
	local vlrDescon		:=	0
	local freteCli		:=	1
	local freteRep		:=	1
	local xcCliente		:=	SC5->C5_CLIENTE
	local xcLoja		:=	SC5->C5_LOJACLI
	local xcFreteMB		:=	SC5->C5_FRETEMB
	local xcVend1		:=	SC5->C5_VEND1
	local xcVend2		:=	SC5->C5_VEND2
	local xcVend3		:=	SC5->C5_VEND3
	local retSaldo		:=	{}
	local percComis		:=	{}
	local buscaTES		:=	{}
	Local lComFlex      := .F.

	DA0->(dbSeek(xFilial('DA0') + xcTabela))
	DA1->(dbSeek(xFilial("DA1") + xcTabela + xcProduto))

	SC6->C6_XPRCTAB	:=	DA1->DA1_PRCVEN
	SC6->C6_XEMISSA	:=	SC5->C5_EMISSAO
	//SC6->C6_ZZNCM	:=	SB1->B1_POSIPI

	lComFlex := DA0->DA0_XTPCOM == 'F'

	//Validacao para verificar desconto por politica interna (Frete Retira / Pgto Antecipado)
	If DA0->DA0_XDESRET > 0 .And. SC5->C5_FRETEMB == '4'
		SC6->C6_XDESRET :=	DA0->DA0_XDESRET
	Else
		SC6->C6_XDESRET	:= 0
	EndIf

	If DA0->DA0_XDESANT > 0 .And. SC5->C5_CONDPAG == '001'
		SC6->C6_XDESANT :=  DA0->DA0_XDESANT
	else
		SC6->C6_XDESANT := 0	
	EndIf

	If SC6->C6_XDESANT+SC6->C6_XDESRET > 0 .And. !lMsgInt
		SC6->C6_XOBSIMP := AllTrim(SC6->C6_XOBSIMP)+'|DESCONTO POLITICA INTERNA (RETIRA/ANTECIPADO)'
		cMsgInt := AllTrim(cMsgInt)+'|Pedido com desconto de política interna: '
		lMsgInt := .T.
		If SC6->C6_XDESANT > 0
			cMsgInt += Transform(SC6->C6_XDESANT,'@E 99.99%')+' Pagamento Antecipado '
		EndIf
		If SC6->C6_XDESRET > 0
			cMsgInt += ' + '+Transform(SC6->C6_XDESRET,'@E 99.99%')+' Frete Retira '
		EndIf
	EndIf

	//aFreteSP := TCSPEXEC("sp_pedidoCalculoFrete",  xcProduto, xcTabela, xcCliente, xcLoja, xcFreteMB, xcVend1, 'TABELAS')
	/*
	If ValType(aFreteSP) == "A"
		aliqFrete := val(aFreteSP[1])//val(TCSPEXEC("sp_pedidoCalculoFrete",  xcProduto, xcTabela, xcCliente, xcLoja, xcFreteMB, xcVend1, 'TABELAS')[1])

		freteRep := aliqFrete
		// ajuste da aliquota do frete em relação
		aliqFrete	:=	iif((xcFreteMB $ '1|3' .or. SA1->A1_EST == 'SP'), aliqFrete - 4, aliqFrete)
		aliqFrete	:=	iif(estadoUf $ 'ES|RJ|', 0, aliqFrete)
		aliqFrete	:=	iif(aliqFrete < 0, 0, aliqFrete)

		freteCli := aliqFrete
	Else
		SC6->C6_XOBSIMP := AllTrim(SC6->C6_XOBSIMP)+"|PROBLEMA NO CALCULO DO FRETE "+xcProduto+'-'+xcTabela+'-'+xcCliente+'-'+xcLoja+'-'+xcFreteMB+'|'
		Conout('[IMPPEDMB] - ITEM COM PROBLEMA NO CALCULO DE FRETE '+SC5->C5_XPEDEMP)
		Freterep := aliqFrete := 0
	EndIf
	*/
	
	If SC5->C5_FRETEMB == '2'
		Conout('[IMPPEDMB] - PEDIDO FRETE CIF')
		FreteCli := Val(Tabela("ZY",SA1->A1_EST))
		Freterep := FreteCli
	Else
		Conout('[IMPPEDMB] - PEDIDO FRETE FOB/REDESPACHO')
		FreteCli := 0
		Freterep := FreteCli
	EndIf

	//Calculo do Frete para compor o valor dos descontos
	xnQtdeProd	:=	SC6->C6_QTDVEN

	if DA0->DA0_XFRTIN == 'S'
		vlrTabela	:=	ROUND(DA1->DA1_PRCVEN, 2)
	else
		vlrTabela	:=	ROUND(DA1->DA1_PRCVEN/((100 - freteCli)/100), 2)
	endif

	xcTipoOper := If(empty(SC6->C6_ZZTPOPE), SC5->C5_ZZTPOPE, SC6->C6_ZZTPOPE)
	buscaTES := TCSPEXEC("sp_pedidoBuscaTES",  xcCliente, xcLoja, xcTipoOper, SC5->C5_TIPO, xcProduto, 'TES')
	buscaTES := StrTokArr(buscaTES[1], '|')

	if buscaTES[1] == 'XYZ'
		SC6->C6_XOBSIMP := AllTrim(SC6->C6_XOBSIMP)+'|TES INTELIGENTE - SEM CADASTRO'
	endif
	SC6->C6_TES		:=	buscaTES[1]
	SC6->C6_CF		:=	buscaTES[2]
	SC6->C6_CLASFIS	:=	buscaTES[3]

	//vlrDescon	:=	vlrTabela - ROUND((vlrTabela * xnDesc) / 100, 2)
	vlrDescon	:=	SC6->C6_PRCVEN
	vlrDesPol := 0
				
	vlrTotal	:=	round(vlrDescon * xnQtdeProd, 2)
	vlrFrete	:=	ROUND(vlrDescon * (freteRep/100) * xnQtdeProd, 2)
	vlrBruto	:=	vlrTabela * xnQtdeProd
		
	//Valor do pedido de acordo com a digitacao
	SC6->C6_VALOR:=	vlrTotal
		
	if xnQtdeProd > 0 .and. xcTabela == '709'
		retSaldo := TCSPEXEC("spComercialTabelaLimite709", xcTabela, xcProduto, 0)
		if xnQtdeProd > retSaldo[1]
			SC6->C6_XOBSIMP := AllTrim(SC6->C6_XOBSIMP)+ '|Qtde Maior que saldo na Tabela: ' + alltrim(str(retSaldo[1]))
			xnQtdeProd := retSaldo[1]
		endif
	endif

	xnValJur	:=	vlrTotal *  (xnPercJur / 100)

	//calculo do frete a partir da informacao no cabec do pedido
	SC6->C6_ZPRCUNI		:=	vlrDescon
	SC6->C6_PRCVEN		:=	vlrDescon
	SC6->C6_PRUNIT		:=	vlrDescon
	SC6->C6_QTDLIB		:=	xnQtdeProd

	vlrDescon	:=	vlrBruto - round(vlrDescon * xnQtdeProd, 2)
	//percDescon	:=	round((vlrDescon / vlrBruto) * 100,2)
	//percDescon	:=	Int((vlrDescon / vlrBruto) * 100)
	
	percDescon := ZB6->ZB6_DESCON

	If percDescon >= 100
		percDescon := 99
	EndIf

	If percDescon <= -100
		percDescon := -99
	EndIf

	SC6->C6_XVLDESC	:=	vlrDescon
	SC6->C6_XPERDES	:=	percDescon
	SC6->C6_XFRTINC	:=	DA0->DA0_XFRTIN
	SC6->C6_ZPERFRT	:=	freteRep  //-- ((100 - freteRep)/100))
	SC6->C6_ZFRETE 	:=	vlrFrete
	SC6->C6_XVLRBRU	:=	round(vlrBruto + xnValJur, 2)
	SC6->C6_XVALJUR	:=	xnValJur
	SC6->C6_XPERJUR	:=	xnPercJur
	SC6->C6_ZBASCOM	:=	vlrBruto - vlrFrete - vlrDescon

	//Calculando o preco unitario
	SC6->C6_ZPRCUNI := round(SC6->C6_ZBASCOM / SC6->C6_QTDVEN,2)

	/*If !lComFlex
		percComis := TCSPEXEC("sp_pedidoCalculoComissao",  xcProduto, xcTabela, percDescon, xcCliente, xcLoja, xcFreteMB, xcVend1, xcVend2, xcVend3, 'COMISSAO')
		percComis := StrTokArr(percComis[1], '|')

		SC6->C6_COMIS1	:=	val(percComis[1])
		SC6->C6_COMIS2	:=	val(percComis[2])
		SC6->C6_COMIS3	:=	val(percComis[3])
		SC6->C6_XTIPCOM	:=	percComis[4]
	Else
		SC6->C6_XTIPCOM := 'X'
		SC6->C6_COMIS1  := ZB6->ZB6_PCOMISS
		SC6->C6_ZBASCOM := ZB6->ZB6_BASCOM
	EndIf*/
	SC6->C6_XTIPCOM := 'X'
	SC6->C6_COMIS1  := ZB6->ZB6_PCOMISS
	//SC6->C6_ZBASCOM := ZB6->ZB6_BASCOM
	
	SC6->C6_ZVALCOM	:=	round(SC6->C6_ZBASCOM * (SC6->C6_COMIS1 / 100),2)
	SC6->C6_XVLCOMG :=	round(SC6->C6_VALOR * (SC6->C6_COMIS2 / 100),2)
	SC6->C6_XVLCOMD	:=	round(SC6->C6_VALOR * (SC6->C6_COMIS3 / 100),2)
	
	SC6->C6_XGRPVAR	:=	SB1->B1_XGRPVAR
		
	//Etapa Final - Verificacao de politica interna de desconto -----------------
	If SC6->C6_XDESRET	> 0
		SC6->C6_PRCVEN	:= Round(SC6->C6_PRCVEN  * ( 1 - (SC6->C6_XDESRET/100) ),2)
		SC6->C6_PRUNIT	:= Round(SC6->C6_PRUNIT  * ( 1 - (SC6->C6_XDESRET/100) ),2)
		SC6->C6_VALOR   := Round(SC6->C6_VALOR   * ( 1 - (SC6->C6_XDESRET/100) ),2)
		SC6->C6_ZFRETE 	:= Round(SC6->C6_ZFRETE  * ( 1 - (SC6->C6_XDESRET/100) ),2)
	EndIf
	If 	SC6->C6_XDESANT > 0
		SC6->C6_PRCVEN	:= Round(SC6->C6_PRCVEN  * ( 1 - (SC6->C6_XDESANT/100) ),2)
		SC6->C6_PRUNIT	:= Round(SC6->C6_PRUNIT  * ( 1 - (SC6->C6_XDESANT/100) ),2)
		SC6->C6_VALOR   := Round(SC6->C6_VALOR   * ( 1 - (SC6->C6_XDESANT/100) ),2)
		SC6->C6_ZFRETE 	:= Round(SC6->C6_ZFRETE  * ( 1 - (SC6->C6_XDESANT/100) ),2)
	EndIf
	//----------------------------------------------------------------
	SC6->C6_VALOR := Round( SC6->C6_PRCVEN* xnQtdeProd , 2 )

do case
case DA0->DA0_ZZMARG == '4'
	if SC6->C6_PRCVEN <>  DA1->DA1_PRCVEN
		SC6->C6_XOBSIMP := AllTrim(SC6->C6_XOBSIMP)+'Tabela tipo Feirinha, Nao Pode alterar o preco'
		//SC6->C6_QTDVEN := 0
		//SC6->C6_PRCVEN :=  DA1->DA1_PRCVEN
		//SC6->C6_ZPRCUNI :=  DA1->DA1_PRCVEN
	endif
case DA0->DA0_ZZMARG == '3'
	if SC6->C6_PRCVEN <>  DA1->DA1_PRCVEN
		SC6->C6_XOBSIMP := AllTrim(SC6->C6_XOBSIMP)+'Tabela fixa, Nao Pode alterar o preco'
		//SC6->C6_QTDVEN  := 0
		//SC6->C6_PRCVEN  :=  DA1->DA1_PRCVEN
		//SC6->C6_ZPRCUNI :=  DA1->DA1_PRCVEN
	endif
case DA0->DA0_ZZMARG == '2'
	if SC6->C6_PRCVEN <  DA1->DA1_PRCVEN
		SC6->C6_XOBSIMP := AllTrim(SC6->C6_XOBSIMP)+'Tabela Promocional, O preco deve ser igual ou maior'
		//SC6->C6_QTDVEN  := 0
		//SC6->C6_PRCVEN  :=  DA1->DA1_PRCVEN
		//SC6->C6_ZPRCUNI :=  DA1->DA1_PRCVEN
	endif

end case

if SC6->C6_ZPRCUNI / DA1->DA1_PRCVEN > 1.5
	SC6->C6_XOBSIMP := AllTrim(SC6->C6_XOBSIMP)+'|Produto com mais de 50% de aumento'
endif

SC6->C6_VALOR := Round( SC6->C6_PRCVEN * xnQtdeProd , 2 )

Return()

//posiciona as tabelas para iniciar os trabalhos
static function xfPosic()

	dbSelectArea('SA1')
	SA1->(DbSetOrder(1))

	dbSelectArea('AOB')
	AOB->(DbSetOrder(2))

	dbSelectArea('SA2')
	SA2->(DbSetOrder(1))

	dbSelectArea('SA3')
	SA3->(DbSetOrder(1))

	dbSelectArea('SB1')
	SB1->(DbSetOrder(1))
	SB1->(DbSeek(xFilial("SB1") + xcProduto))

	dbSelectArea('SB2')
	SB2->(DbSetOrder(1))
	SB2->(DbSeek(xFilial("SB2")+xcProduto+"10"))

	dbSelectArea('SB5')
	SB5->(DbSetOrder(1))
	SB5->(DbSeek(xFilial("SB5") + xcProduto))

	dbSelectArea('DA0')
	DA0->(DbSetOrder(1))

	dbSelectArea('DA1')
	DA1->(DbSetOrder(1))
	DA1->(dbSeek(xFilial("DA1") + xcTabela + xcProduto))

	dbSelectArea('SX5')
	SX5->(dbSetOrder(1))

	dbSelectArea('SZ1')
	SZ1->(DbSetOrder(1))

	dbSelectArea('PAC')
	PAC->(DbSetOrder(1)) //PAC_FILIAL, PAC_TABELA, PAC_CHAVE, R_E_C_N_O_, D_E_L_E_T_

	dbSelectArea('SE4')
	SE4->(DbSetOrder(1)) //E4_FILIAL, E4_CODIGO, R_E_C_N_O_, D_E_L_E_T_
	SE4->(dbSeek(xFilial("DA1") + SC5->C5_CONDPAG))

return

Static Function MbMailPv(cpdf)

	dbSelectAre('SA1')
	dbSetOrder(1)
	dbSeek(xFilial('SA1')+SC5->C5_CLIENT+SC5->C5_LOJACLI)

	dbSelectArea('SA3')
	dbSetOrder(1)
	dbSeek(xFilial('SA3')+SC5->C5_VEND1)

	If Upper(GetEnvServer())== "GUARANIDEV"
		cMailVnd := 'tic02@plasticos.com.br'
	Else
		cMailVnd := AllTrim(SA3->A3_EMAIL)
	EndIf
	cMailVnd += ';tic02@plasticos.com.br;suportevj@plasticosmb.com.br;suporte@plasticosmb.com.br;suporte.guarani@plasticosmb.com.br'

	If AllTrim(SA3->A3_SUPER) == "973"
		cMailVnd += ";vendas.adm@plasticosmb.com.br"
	EndIf
	
	aFrete := ConvCombo('C5_FRETEMB')

	cMsg := '<p align="center"><font face="arial" size="5">Recebimento de Pedido Guarani</font></p>'
	cMsg += '<img src ="http://plasticosmb.com.br/images/png/logo.png" width="140">'
	cMsg += '<br><table width="100%" height="234" border="0">'
	cMsg += '<tbody>'
	cMsg += '<tr>'

	cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Data/Hora Recebimento</b></font></td>'
	cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+Dtoc(Date())+' - '+Time()+'</font></td></tr>'

	cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Emissão Pedido</b></font></td>'
	cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+Dtoc(SC5->C5_EMISSAO)+'</font></td></tr>'

	cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>RC</b></font></td>'
	cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+AllTrim(SC5->C5_VEND1)+' - '+RetField('SA3',1,xFilial('SA3')+SC5->C5_VEND1,'A3_NOME')+'</font></td></tr>'

	cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Cliente</b></font></td>'
	cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+SC5->C5_CLIENT+'/'+SC5->C5_LOJACLI+'</font></td></tr>'

	cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Razão Social</b></font></td>'
	cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+SA1->A1_NOME+'</font></td></tr>'
	cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Nome Fantasia</b></font></td>'
	cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+SA1->A1_NREDUZ+'</font></td></tr>'
	cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Pedido Guarani</b></font></td>'
	cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+SC5->C5_XPEDEMP+'</font></td></tr>'

	cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Pedido Totvs</b></font></td>'
	cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+SC5->C5_NUM+'</font></td></tr>'

	cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Frete</b></font></td>'
	cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+ConvCombo('C5_FRETEMB')[Val(SC5->C5_FRETEMB)]+'</font></td></tr>'

	cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Cond. Pagto</b></font></td>'
	cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+SC5->C5_CONDPAG+'-'+RetField('SE4',1,xFilial('SE4')+SC5->C5_CONDPAG,'E4_DESCRI')+'</font></td></tr>'

	cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Valor</b></font></td>'
	cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+Transform(SC5->C5_ZTOTPED,'@E 999,999,999.99')+'</font></td></tr>'

	cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Observacao Pedido</b></font></td>'
	cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+AllTrim(SC5->C5_ZZOBPED)+'</font></td></tr>'

	If !Empty(cMsgInt)
		cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Mensagem Integração</b></font></td>'
		cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+cMsgInt+'</font></td></tr>'
	EndIf

	If !Empty(SC5->C5_ZMENSTA)
		cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Mensagem Política Interna</b></font></td>'
		cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+AllTrim(SC5->C5_ZMENSTA)+'</font></td></tr>'
	EndIF

	cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Responsável Interno</b></font></td>'
	cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+UsrFullName(SA3->A3_XRESPON)+'</font></td></tr>'

	cMsg += '</table><br>*Este é um e-mail gerado automaticamente, favor não reponder ao mesmo. Em caso de dúvidas, entre em contato com seu gestor.'
	Conout('[IMPPEDMB] - '+SC5->C5_NUM+' Enviando email Para :'+cMailVnd)
	
	If Upper(GetEnvServer()) == "GUARANIJOB" .Or. Upper(GetEnvServer())== "SCHEDULE" .Or. Upper(GetEnvServer())== "GUARANI" .Or. Upper(GetEnvServer())== "GUARANIDEV"
		U_MBEnvMail(If(Upper(GetEnvServer())=="GUARANIDEV",'[PEDIDO TESTE] ','')+'Recepção de Pedido Guarani [Pedido Totvs '+AllTrim(SC5->C5_NUM)+'][Cliente '+AllTrim(SA1->A1_NREDUZ)+']',cMailVnd,,cmsg,cpdf,.T.)
	EndIf

	if SC5->C5_BLQ=="1" .and. .not. (LBLQPLT)
    CMAILVND := "tic02@plasticos.com.br;suportevj@plasticosmb.com.br;suporte@plasticosmb.com.br;suporte.guarani@plasticosmb.com.br"
    CMSG := '<p align="center"><font face="arial" size="5">Recebimento de Pedido Guarani</font></p>'
    CMSG += '<img src ="http://plasticosmb.com.br/images/png/logo.png" width="140">'
    CMSG += '<br><table width="100%" height="234" border="0">'
    CMSG += "<tbody>"
    CMSG += "<tr>"

    CMSG += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Data/Hora Recebimento</b></font></td>'
    CMSG += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+DTOC(DATE())+" - "+TIME()+"</font></td></tr>"

    CMSG += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Emissão Pedido</b></font></td>'
    CMSG += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+DTOC(SC5->C5_EMISSAO)+"</font></td></tr>"

    CMSG += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>RC</b></font></td>'
    CMSG += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+ alltrim(SC5->C5_VEND1)+" - "+RETFIELD("SA3",1,XFILIAL("SA3")+SC5->C5_VEND1,"A3_NOME")+"</font></td></tr>"

    CMSG += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Cliente</b></font></td>'
    CMSG += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+SC5->C5_CLIENT+"/"+SC5->C5_LOJACLI+"</font></td></tr>"

    CMSG += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Razão Social</b></font></td>'
    CMSG += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+SA1->A1_NOME+"</font></td></tr>"
    CMSG += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Nome Fantasia</b></font></td>'
    CMSG += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+SA1->A1_NREDUZ+"</font></td></tr>"
    CMSG += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Pedido Guarani</b></font></td>'
    CMSG += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+SC5->C5_XPEDEMP+"</font></td></tr>"
    CMSG += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Pedido Totvs</b></font></td>'
    CMSG += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+SC5->C5_NUM+"</font></td></tr>"

    CMSG += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Responsável Interno</b></font></td>'
    CMSG += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+USRFULLNAME(SA3->A3_XRESPON)+"</font></td></tr>"

    CMSG += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Pontos</b></font></td>'
    CMSG += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+TRANSFORM(SC5->C5_XRESULT,"@E 999.99")+"</font></td></tr></table>"

    U_MBENVMAIL(iif( upper(GETENVSERVER())=="GUARANIDEV","[PEDIDO TESTE] ","")+"Bloqueio de Pedido Guarani/Totvs [Pedido Totvs "+ alltrim(SC5->C5_NUM)+"][Cliente "+ alltrim(SA1->A1_NREDUZ)+"]",CMAILVND,,CMSG,"", .T. )
endif

if SC5->C5_BLQ=="1" .and. LBLQPLT
    CMAILVND := "tic02@plasticos.com.br;suportevj@plasticosmb.com.br;suporte@plasticosmb.com.br;suporte.guarani@plasticosmb.com.br"+CMAILSUP
    CMSG := '<p align="center"><font face="arial" size="5">Recebimento de Pedido Guarani</font></p>'
    CMSG += '<img src ="http://plasticosmb.com.br/images/png/logo.png" width="140">'
    CMSG += '<br><table width="100%" height="234" border="0">'
    CMSG += "<tbody>"
    CMSG += "<tr>"

    CMSG += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Data/Hora Recebimento</b></font></td>'
    CMSG += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+DTOC(DATE())+" - "+TIME()+"</font></td></tr>"

    CMSG += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Emissão Pedido</b></font></td>'
    CMSG += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+DTOC(SC5->C5_EMISSAO)+"</font></td></tr>"

    CMSG += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>RC</b></font></td>'
    CMSG += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+ alltrim(SC5->C5_VEND1)+" - "+RETFIELD("SA3",1,XFILIAL("SA3")+SC5->C5_VEND1,"A3_NOME")+"</font></td></tr>"

    CMSG += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Cliente</b></font></td>'
    CMSG += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+SC5->C5_CLIENT+"/"+SC5->C5_LOJACLI+"</font></td></tr>"

    CMSG += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Razão Social</b></font></td>'
    CMSG += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+SA1->A1_NOME+"</font></td></tr>"
    CMSG += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Nome Fantasia</b></font></td>'
    CMSG += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+SA1->A1_NREDUZ+"</font></td></tr>"
    CMSG += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Pedido Guarani</b></font></td>'
    CMSG += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+SC5->C5_XPEDEMP+"</font></td></tr>"
    CMSG += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Pedido Totvs</b></font></td>'
    CMSG += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+SC5->C5_NUM+"</font></td></tr>"

    CMSG += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Responsável Interno</b></font></td>'
    CMSG += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+USRFULLNAME(SA3->A3_XRESPON)+"</font></td></tr>"

    CMSG += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Desconto</b></font></td>'
    CMSG += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+TRANSFORM(NPERDESC,"@E 999.99")+"</font></td></tr></table>"

    U_MBENVMAIL(iif( upper(GETENVSERVER())=="GUARANIDEV","[PEDIDO TESTE] ","")+"Bloqueio de Pedido Guarani/Totvs [Pedido Totvs "+ alltrim(SC5->C5_NUM)+"][Cliente "+ alltrim(SA1->A1_NREDUZ)+"]",CMAILVND,,CMSG,CPDF, .T. )
endif

Return()

Static Function ConvCombo(cCampo)

	Local aArea := GetArea()
	Local aRet  := {}
	Local cCombo := ''
	Local aCombo := {}

	dbSelectArea('SX3')
	dbSetOrder(2)
	If dbSeek(cCampo)

		cCombo := AllTrim(X3CBox())
		aCombo := Strtokarr2( cCombo, ';')
		For i := 1 To Len(aCombo)
			aCombo[i] := SubStr( aCombo[i], At('=',aCombo[i]) + 1 )
		Next i
	EndIf
	RestArea(aArea)
Return(aCombo)

Static Function CalcDesc(cNumPed)

Local aArea := GetArea()
Local cAlias := GetNextAlias()
Local cQuery := ""
Local nRet := 0
cQuery := "SELECT IsNull(ROUND((1-( BASE/NullIf(LIQ,0)))*100,1),0) DESCONTO FROM ( "
cQuery += " SELECT "
cQuery += "SUM(ROUND(( C6_PRCVEN / (1-(C6_XDESANT/100)) / (1-(C6_XDESRET/100)) )*C6_QTDVEN ,  2) )BASE, "
cQuery += "SUM(C6_XVLRBRU) LIQ "
cQuery += "FROM SC6010 WHERE C6_NUM = '"+cNumPed+"' "
cQuery += "AND D_E_L_E_T_ = ' ' "
cQuery += ")AS RESULT"
dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAlias,.T.,.T.)
If !(cAlias)->(Eof())
	nRet := (cAlias)->DESCONTO
EndIf
(cAlias)->(dbCloseArea())
RestArea(aArea)
Return(nRet)


User Function ReimpMb()

If MsgYesNo('Confirma Excluir/Reimportar o pedido '+ AllTrim(ZB5->ZB5_PEDEMP)+' ?')

	dbSelectArea('SC5')
	dbSetOrder(1)
	If dbSeek(xFilial('SC5')+ZB5->ZB5_NUM)
		MsgAlert('Existe um pedido no sistema atrelado a esta importação ('+ZB5->ZB5_NUM+') antes de prosseguir com a reimportação será necessário cancelar o mesmo','Sincronização Guarani X Totvs')
		dbSelectArea('SC5')
		dbSetOrder(1)
		dbSeek(xFilial('SC5')+ZB5->ZB5_NUM)
		U_MBPV002()
		FWMsgRun(, {|| MBCanPed(ZB5->ZB5_NUM) }, "Processando", "Excluindo Pedido...")
	EndIf
	dbSelectArea('ZB6')
	dbSetOrder(1)
	If dbSeek(xFilial('ZB6')+ZB5->ZB5_PEDEMP)
		While !ZB6->(Eof()) .And. ZB6->ZB6_FILIAL+ZB6->ZB6_PEDEMP == ZB5->ZB5_FILIAL+ZB5->ZB5_PEDEMP
			RecLock('ZB6',.F.)
			Replace ZB6->ZB6_PEDCLI With 'Exluido por '+cUserName
			ZB6->(dbDelete())
			MsUnlock('ZB6')
			ZB6->(DbSkip())
		EndDo
	EndIF
	RecLock('ZB5',.F.)
	Replace ZB5->ZB5_PEDCLI With 'Excluido por '+cUserName+ ' Em: '+dtoc(Date())+' - '+Time()
	ZB5->(dbDelete())
	MsUnlock('ZB6')
	cUpd := "UPDATE AND_HISTPEDCAB SET HPC_IMPORTADO = NULL WHERE HPC_NUMPEDIDOEMP  = '"+AllTrim(ZB5->ZB5_PEDEMP)+"' "
	TCSQLEXEC(cUpd)
	DBCommitAll()
	MsgInfo('Pedido Em fila para reimportação')
EndIf

Return()

Static Function MBCanPed(cNumPed)

dbSelectArea('SC9')
dbSetOrder(1)
If dbSeek(xFilial('SC9')+cNumPed)
	While !SC9->(Eof()) .And. SC9->C9_FILIAL+SC9->C9_PEDIDO == xFilial('SC9')+cNumPed
		RecLock('SC9',.F.)
		SC9->(dbDelete())
		MsUnlock('SC9')
		SC9->(DbSkip())
	EndDo
EndIf

dbSelectArea('SC6')
dbSetOrder(1)
If dbSeek(xFilial('SC6')+cNumPed)
	While !SC6->(Eof()) .And. SC6->C6_FILIAL+SC6->C6_NUM == xFilial('SC6')+cNumPed
		RecLock('SC6',.F.)
		SC6->(dbDelete())
		MsUnlock('SC6')
		SC6->(DbSkip())
	EndDo
EndIf

dbSelectArea('SC5')
dbSetOrder(1)
dbSeek(xFilial('SC5')+cNumPed)
RecLock('SC5',.F.)
Replace SC5->C5_ZMENSTA With 'Pedido Exluído por '+cUserName
SC5->(dbDelete())
MsUnlock('SC5')

Return()

Static Function PoliticaMB(cGrupo,nValPV)

Local cQuery := ""
Local cAlias := GetNextAlias()
Local aRet  := {}

cQuery := "SELECT ZBH_IDPOL, ZBH_DESC, ZBH_PRAZOM FROM ZBH010 "
cQuery += "WHERE ZBH_FILIAL = '  ' "
cQuery += "AND ZBH_MACROR = '"+cGrupo+"' "
cQuery += "AND  "+alltrim(str(nValPv))+"  >= ZBH_PEDMIN AND  "+alltrim(str(nValPv))+" <= ZBH_PEDMAX "
cQuery += "AND D_E_L_E_T_ =' '"
dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAlias,.T.,.T.)
If !(cAlias)->(Eof())
	aRet := {(cAlias)->ZBH_IDPOL,(cAlias)->ZBH_DESC, (calias)->ZBH_PRAZOM}
Else
	aRet := {'ZZZZZZ',0,0}
EndIf
(cAlias)->(dbCloseArea())

Return(aRet)


User Function TstPolitica()

MsgRun("Preparando Ambiente","Politicas MB" , { || RPCSetEnv( '01', '01', ,,,, {}) } )
dbSelectArea('SC5')
dbGoBottom()
nVal := SC5->C5_ZTOTPED
PoliticaMB('000001',nVal)

Return()

Static Function BuscaCond(cCond)

Local cquery     := ""
Local cAlias     := GetNextAlias()
Local cCondPesq  := Replace(SubStr(cCond,1,Len(cCond)-1),"/",",")
Local cRet       := ''
Local aArea      := GetArea()
cQuery := "SELECT * FROM SE4010 WHERE E4_FILIAL = '01' AND E4_COND ='"+cCondPesq+"' AND D_E_L_E_T_ = ' ' AND E4_XTPCOND <> 'F' "
dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAlias,.T.,.T.)
If !(calias)->(Eof())
	cRet := (cAlias)->E4_CODIGO
EndIf
(cAlias)->(dbCloseArea())
RestArea(aArea)

Return(cRet)

Static Function fMbFiltros()

Local aArea := GetArea()
Local cAlias := GetNextAlias()
Local cQuery := ''
Conout('[IMPPEDMB] - INICIO VERIFICACAO DE REGRAS AUTOMATICAS.')
//Primeira Regra -- Pedido até 2.000 com cliente novo [A1]
If SC5->C5_ZTOTPED <= 2000
	cQuery := "SELECT SUM(ITEM) ITEM FROM ( "
	cQuery += "SELECT COUNT(*) ITEM FROM SF2010 WHERE F2_FILIAL = '"+xFilial('SF2')+"' "
	cQuery += "AND F2_CLIENT = '"+SC5->C5_CLIENT+"' AND F2_LOJA = '"+SC5->C5_LOJACLI+"' "
	cQuery += "AND D_E_L_E_T_ = ' ' "
	cQuery += "UNION "
	cQuery += "SELECT COUNT(*) ITEM FROM SE1010 WHERE E1_FILIAL = '"+xFilial('SE1')+"' " 
	cQuery += "AND E1_CLIENTE = '"+SC5->C5_CLIENT+"' AND E1_LOJA = '"+SC5->C5_LOJACLI+"' "
	cQuery += "AND D_E_L_E_T_ = ' ' "
	cQuery += ")AS RESULT "
	dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAlias,.T.,.T.)

	If (cAlias)->ITEM == 0
		Conout('[IMPPEDMB] - PEDIDO ENVIADO AO A1')
		//Pedido Direcionado ao Flag A1
		RecLock('ZB8',.T.)
		Replace ZB8->ZB8_FILIAL With xFilial('ZB8')
		Replace ZB8->ZB8_NUM With SC5->C5_NUM
		Replace ZB8->ZB8_DATA With Date()
		Replace ZB8->ZB8_HORA With Time()
		Replace ZB8->ZB8_RESPONS With "INTEGRADOR"
		Replace ZB8->ZB8_MSG With "PEDIDO COM CLIENTE NOVO, VALOR INFERIOR A 2.000 - Boa Vista"
		Replace ZB8->ZB8_DEST With 'A1'
		Replace ZB8->ZB8_ORIGEM With SC5->C5_ZSTATUS
		MsUnlock('ZB8')
		RecLock('SC5',.F.)
		Replace SC5->C5_ZSTATUS With 'A1'
		Replace SC5->C5_ZMENSTA With 'Aprovacao Automatica A1 - Boa Vista' 
		MsUnLock('SC5')
	EndIf
	(cAlias)->(dbCloseArea())

EndIf
Conout('[IMPPEDMB] - FINAL VERIFICACAO DE REGRAS AUTOMATICAS.')
RestArea(aArea)

Return()


Static Function fTab29()

Local aArea := GetArea()
Local cAlias := GetNextAlias()
Local cQuery := ""
Local lRet := .F.

Conout('[IMPPEDMB] ANALISE TAB029')

/*cQuery := "SELECT "
cquery += "COUNT(CASE WHEN C6_ZTABELA = '029' THEN 1 ELSE NULL END)TAB29,"
cQuery += "COUNT(*) TOTAL "
cQuery += "FROM SC6010 WHERE C6_NUM = '"SC5->C5_NUM"' "
cQuery +=  "AND D_E_L_E_T_ = ' '"*/
cQuery := "SELECT "
cQuery += "COUNT(CASE WHEN ZB6_TABELA = '029' THEN 1 ELSE NULL END)TAB29, "
cQuery += "COUNT(*)TOTAL "
cQuery += "FROM ZB6010  "
cQuery += "where ZB6_FILIAL = '01' AND ZB6_PEDEMP = '"+AllTrim(SC5->C5_XPEDEMP)+"' "
cQuery += "AND D_E_L_E_T_ = ' '"
dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAlias,.T.,.T.)
If !(cAlias)->(eof()) 
	//lRet := (cAlias)->TAB29 == (cAlias)->TOTAL .And. (cAlias)->TOTAL > 0
	lRet := (cAlias)->TAB29  > 0
EndIf
(cAlias)->(dbCloseArea())
RestArea(aArea)
cLog := If(lRet,'[TAB29] PEDIDO TABELA 029','[TAB29] PEDIDO NAO EH TABELA 029')
Conout(cLog)

Return(lRet)


User Function GrvZZ5(cPedido)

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

Conout('[IMPPEDMB] Gerando analise de pedido '+cPedido)

dbSelectArea('SC5')
dbSetOrder(1)
DbSeek(xFilial('SC5')+cPedido)

dbSelectArea('SA1')
dbSetOrder(1)
dbSeek(xFilial('SA1')+SC5->C5_CLIENT+SC5->C5_LOJACLI)

nLcCli := SA1->A1_LC
dDtCad := SA1->A1_DTCAD


cQrySeq := "SELECT ISNULL(MAX(ZZ5_SEQUEN),'001') SEQUENCIA FROM ZZ5010 WHERE ZZ5_FILIAL = '  ' AND ZZ5_PEDIDO = '"+SC5->C5_NUM+"' AND ZZ5_SEQUEN !='      ' AND D_E_L_E_T_ = ' '"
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
	cQryCli += "FROM SF2010 SF2 WITH (NOLOCK), SA1010 SA1 With (NOLOCK) WHERE F2_FILIAL = '01' AND F2_TIPO = 'N' "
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
cQryPed +="FROM SC5010 WITH (NOLOCK) WHERE C5_FILIAL = '01' "
cQryPed +="AND C5_CLIENT = '"+SA1->A1_COD+"' AND C5_LOJACLI = '"+SA1->A1_LOJA+"' "
cQryPed +="AND C5_NUM !='"+cPedido+"' "
cQryPed +="AND D_E_L_E_T_ = ' ' AND C5_NOTA = '        ' "
cAliasPed := MpSysOpenQuery(cQryPed) 
nPedAbe := (cAliasPed)->PEDIDOS
nValPed := (caliasPed)->VPEDIDOS

If !Empty(SA1->A1_GRPVEN)
	cQryPed := "SELECT "
	cQryPed +="SUM(C5_XVLRBRU) VPEDIDOS, "
	cQryPed +="COUNT(C5_NUM) PEDIDOS "
	cQryPed +="FROM SC5010 SC5 WITH (NOLOCK), SA1010 SA1 With (NOLOCK) WHERE C5_FILIAL = '01' AND A1_FILIAL = '  ' "
	cQryPed +="AND C5_CLIENT = A1_COD AND C5_LOJACLI = A1_LOJA "
	cQryPed +="AND C5_NUM !='"+cPedido+"' "
	cQryPed +="AND SC5.D_E_L_E_T_ = ' ' AND C5_NOTA = '        ' AND SA1.D_E_L_E_T_ = ' ' "
	cQryPed +=" AND A1_GRPVEN = '"+SA1->A1_GRPVEN+"' "
	cAliasPed := MpSysOpenQuery(cQryPed) 
	nPedAbeg := (cAliasPed)->PEDIDOS
	nValPedg := (caliasPed)->VPEDIDOS
	
Else
	nPedAbeg := 0
	nValPedg := 0
EndIF

If !Empty(SA1->A1_GRPVEN)
	cQryLcGrp := "SELECT SUM(A1_LC) LCG FROM SA1010 WHERE A1_GRPVEN = '"+SA1->A1_GRPVEN+"' AND D_E_L_E_T_ = ' ' "
	cAliasLcG := MpSysOpenQuery(cQryLcGrp)
	nLcGrp := (cAliasLcG)->LCG
	(cAliasLcG)->(dbCloseArea())

	cQryLojas := "SELECT COUNT(A1_COD) LOJAS FROM SA1010 WHERE A1_GRPVEN = '"+SA1->A1_GRPVEN+"' AND D_E_L_E_T_ = ' ' AND A1_MSBLQL !='1' "
	cAliasLoj := MpSysOpenQuery(cQryLojas)
	nLojas := (cAliasLoj)->LOJAS
	(cAliasLoj)->(DBCLOSEAREA())

Else
	nLojas := 0
	nLcGrp := 0
EndIf

(cAliasFin)->(dbCloseArea())
(cAliasCli)->(dbCloseArea())
(cAliasPed)->(dbCloseArea())

RecLock('ZZ5',.T.)

Replace ZZ5->ZZ5_FILIAL With xFilial('ZZ5')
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

MsUnlock('ZZ5')

RestArea(aArea)
Conout('[IMPPEDMB] Finalizada analise de pedido '+cPedido)
Return()


User Function TstZZ5()

MsgRun("Preparando Ambiente","Importação de Clientes MB." , { || RPCSetEnv( '01', '01', ,,,, {}) } )
dbSelectArea('ZZ5')
dbSelectArea('SC5')
dbSetOrder(1)
aPeds := {'01176143','01176135'}
For p := 1 to Len(aPeds)
	dbSeek(aPeds[p])
	U_GrvZZ5(sc5->c5_num)
Next p

Return()

User Function RecCuba()

MsgRun("Preparando Ambiente","Importação de Clientes MB." , { || RPCSetEnv( '01', '01', ,,,, {}) } )
dbSelectArea('SC6')
dbSetOrder(1)

ntotCub := 0
If dbSeek(xFilial('SC6')+'174642')
	While !SC6->(Eof()) .And. SC6->C6_FILIAL+SC6->C6_NUM == xFilial('SC6')+'174642'

		nCuba := round(U_MBCALCUB(SC6->C6_PRODUTO,SC6->C6_QTDVEN,.T.),2)
		RecLock('SC6',.F.)
		Replace SC6->C6_ZZCUBA With nCuba
		ntotCub += nCuba
		MsUnlock('SC6')
		SC6->(dbSkip())
	EndDo
	dbSelectArea('SC5')
	dbSetOrder(1)
	dbSeek(xFilial('SC5')+'174642')
	RecLock('SC5',.F.)
	Replace SC5->C5_ZZCUBA With ntotCub
	MsUnlock('SC5')

EndIf

Return()


User Function MbRegZZ5(cPedido)

If FunName()=="MATA410"
	cPedido := SC5->C5_NUM
else
	cCadastro := 'Avaliação Pedido '+cPedido
EndIf



dbSelectArea('ZZ5')
dbSetOrder(1)
If dbSeek(xFilial('ZZ5')+cPedido)
	AxVisual('ZZ5',ZZ5->(Recno()),1)
Else
	MsgInfo('Pedido Sem registo de avaliação','Implementações MB')
EndIf

Return()


User Function Peganum()

MsgRun("Preparando Ambiente","Importação de Clientes MB." , { || RPCSetEnv( '01', '01', ,,,, {}) } )


nPed := GetSXENum("SC5","C5_NUM")


Return()
