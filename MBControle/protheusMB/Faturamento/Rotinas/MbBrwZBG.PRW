#Include "Protheus.ch"


User Function MbBrwZBG()
aCores := {}
cFiltro := ''
cCadastro := 'Controle de Alcadas Operadores'
Private aRotina := {	{"Pesquisar"	,"AxPesqui",0,1} ,;
		            	{"Visualizar"	,"AxVisual",0,2} ,;
       		      		{"Incluir"		,"U_ZBGINCL",0,3} ,;
           			  	{"Alterar"		,"AxAltera",0,4} ,;
             			{"Excluir"		,"AxDeleta",0,5} }

mBrowse( 6, 1,22,75,"ZBG",,,,,,aCores,,,,,,,,cFiltro)

Return()

User Function ZBGINCL()

Local aButtons := {}
Local aParam := {}

AAdd(aButtons,{ "BMPGROUP",		{|| U_CRDUSERS()}			  ,	"Cadastro de Usuarios", "Usuarios" } )	// Cadastro de Usuarios, "Usuarios"

AxInclui(  "ZBG", 0, 3 ,NIL  ,NIL   ,NIL  ,"AllwaysTrue()", NIL ,NIL      ,aButtons,aParam)

Return()

/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
±±ÉÍÍÍÍÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍËÍÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍËÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍÍÍÍ»±±
±±ºFuncao    ³CRDUSERS ºAutor  ³Wheber Bogdanaviciusº Data ³  13/04/18   º±±
±±ÌÍÍÍÍÍÍÍÍÍÍØÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍ¹±±
±±ºDesc.     ³ Visualizacao dos usuarios do sistema.                      º±±
±±ÌÍÍÍÍÍÍÍÍÍÍØÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¹±±
±±ºUso       ³ Controle de Crédito                                        º±±
±±ÈÍÍÍÍÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¼±±
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
ßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßß
*/

User Function CRDUSERS()

Local nOpcA     := 0  			// Avalia o botao utilizado
Local nUser     := 1  			// Variavel para o List
Local oDlg		:= Nil 			// Dialog Principal
Local oUsers	:= Nil 			// Objeto List
Local cNome     := "" 			// Nome completo selecionado
Local cNReduz   := "" 			// Nome reduzido
Local oSearch 	:= Nil			// Objeto TGet com o texto da procura
Local cSearch 	:= Space(60)	// Texto da procura
Local oBtnLoc	:= Nil			// Botão para localizar
Local oBtnPro	:= Nil			// Botão para localizar o próximo
Local oPanelInf	:= Nil			// Painel inferior com os botoes
Local oPanelRest:= Nil	    	// Paines superior com o listbox
Local lRet		:= .T.	    	// Retorno da funcao
Private aTmkUsers := {}
Private nOpc := 0
//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
//³Usuarios                                                                ³
//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ

DEFINE MSDIALOG oDlg TITLE "Cadastro de Usuários MB" FROM 00,00 TO 250,717 PIXEL OF oMainWnd //Cadastro de Usuarios
	
	oPanelInf:= TPanel():New(0,0,"",oDlg,,,,,,0,15)
	oPanelInf:Align:= CONTROL_ALIGN_BOTTOM
	
	oPanelRest:= TPanel():New(0,0,"",oDlg,,,,,,0,0)
	oPanelRest:Align:= CONTROL_ALIGN_ALLCLIENT

	//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
	//³Carrega os usuários do sistema (SIGAPSS.SPF) ³
	//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
	If Len(aTmkUsers) == 0
		MsgRun("Carregando usuários... Aguarde...","Cadastro de Usuarios",{|| LoadUsers()}) //"Carregando usuários... Aguarde..."####"Cadastro de Usuarios"
	EndIf
	
	If ExistBlock("TMK90USR")
		aTMKUsers := ExecBlock("TMK90USR", .F., .F., { aTMKUsers })
	Endif

	@05,04 LISTBOX oUsers FIELDS ;
				HEADER ;  	
                "ID",;
				"Nome Completo",;
				"Cargo",;	
				"Departamento",;
				"ID"; 
		   		COLSIZES 80,65,65,6;
				ON DbLCLICK (	nOpcA 	:= 1,;
								cNome	:= aTMKUsers[oUsers:nAt,1],;
								cNReduz	:= aTMKUsers[oUsers:nAt,5],;
								cCodUsu	:= aTMKUsers[oUsers:nAt,4],;
								oDlg:End()  );
				ON CHANGE (nUser:= oUsers:nAt) SIZE 0,0 OF oPanelRest PIXEL NOSCROLL					
	oUsers:Align := CONTROL_ALIGN_ALLCLIENT
	oUsers:SetArray(aTMKUsers)
	oUsers:bLine:={||{ aTMKUsers[oUsers:nAt,5],;	// Nome Reduzido 	
                       aTMKUsers[oUsers:nAt,1],;	// Nome 	
					   aTMKUsers[oUsers:nAt,2],;	// Cargo
					   aTMKUsers[oUsers:nAt,3],;	// Departamento
					   aTMKUsers[oUsers:nAt,4]}}	// Codigo do Usuario
						
	oUsers:Refresh()

	If (nOpc <> 2) .AND. (nOpc <> 5) 
		DEFINE SBUTTON FROM 03,295 TYPE 1 ENABLE OF oPanelInf ACTION (	nOpcA	:= 1,;
																	cNome	:= aTMKUsers[oUsers:nAt,1],;
																	cNReduz	:= aTMKUsers[oUsers:nAt,5],;
																	cCodUsu	:= aTMKUsers[oUsers:nAt,4],;
																	oDlg:End()  )
		DEFINE SBUTTON FROM 03,327 TYPE 2 ENABLE OF oPanelInf ACTION (nOpcA := 2, oDlg:End())
		

		@ 004,005 SAY "Procurar"            	SIZE 22,10	OF oPanelInf PIXEL
	    @ 003,028 MSGET oSearch    	VAR cSearch	SIZE 50,8	OF oPanelInf PIXEL COLOR CLR_BLACK
		@ 003,080 BUTTON oBtnLoc PROMPT "Localizar"	SIZE 30,10	OF oPanelInf PIXEL ACTION MsgRun("Localizando...","", {||If(TK091LocUser( oUsers, cSearch, .T. ),oSearch:SetColor(CLR_BLACK,CLR_WHITE),oSearch:SetColor(CLR_WHITE,CLR_HRED))})
		@ 003,112 BUTTON oBtnPro PROMPT "Proximo"	SIZE 30,10	OF oPanelInf PIXEL ACTION MsgRun("Localizando...","", {||If(TK091LocUser( oUsers, cSearch, .F. ),oSearch:SetColor(CLR_BLACK,CLR_WHITE),oSearch:SetColor(CLR_WHITE,CLR_HRED))})
	Else
		DEFINE SBUTTON FROM 03,327 TYPE 2 ENABLE OF oPanelInf ACTION (nOpcA := 2, oDlg:End())	
	Endif

ACTIVATE MSDIALOG oDlg CENTERED

DbSelectArea("ZBG")
DbSetOrder(1)

If((nOpcA == 1) .And. DbSeek(xFilial("ZBG")+cCodUsu))
    MsgInfo('Operador já cadastrado')
    lRet := .F.
Else
//Se o usuario confirmou Ok e a rotina for <> Visualizacao e <> Exclusao
	If (nOpcA == 1)
		M->ZBG_CODUSR := cCodUsu      
		M->ZBG_NOMUSU := Upper(AllTrim(cNome))
	Endif
Endif

Return(lRet)
                                                                                       
Static Function LoadUsers()

Local nI		:= 0	// Contador
Local aUsers	:= {} 	// Array com todos os usuarios do sistema
Local aTmkUSR1:= {} 	// Array com todos os usuarios do sistema mas somente os dados necessarios para a tela.

//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
//³Retorna array com os usuarios.     ³
//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
aUsers:= FWSFAllUsers()

//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
//³Carrega as informacoes necessarias.³
//³                                   ³
//³aTmkUsers[1] = Nome Completo       ³
//³aTmkUsers[2] = Cargo               ³
//³aTmkUsers[3] = Departamento        ³
//³aTmkUsers[4] = ID                  ³ 
//³aTmkUsers[5] = Usuario             ³
//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
For nI:=1 TO Len(aUsers)
	aAdd(aTmkUSR1,{aUsers[nI,4],aUsers[nI,7],aUsers[nI,6],aUsers[nI,2],aUsers[nI,3]})
Next nI
	
aTMKUsers := aSort(aTmkUSR1,,, { |x, y| x[1] < y[1] }) //CRESCENTE Alfabetica

Return()      

/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
±±ÉÍÍÍÍÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍÍÍËÍÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍËÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍÍÍÍ»±±
±±ºPrograma  ³TK091LocUserº Autor ³ Vendas CRM       º Data ³  18/05/08   º±±
±±ÌÍÍÍÍÍÍÍÍÍÍØÍÍÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍ¹±±
±±ºDesc.     ³ Procura um usuário na lista de usuários.                   º±±
±±ÌÍÍÍÍÍÍÍÍÍÍØÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¹±±
±±ºUso       ³ CALL CENTER                                                º±±
±±ÈÍÍÍÍÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¼±±
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
ßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßß
*/
Static Function TK091LocUser( oList, cString, lInicio )
	Static nStartLine		// Controle de próxima procura
	Static nStartCol		// Coluna inicial
	Local nCount 	:= 0	// Contador temporário
	Local nCount2	:= 0	// Contador temporário
	Local lAchou	:= .F.	// Se encontrou a informação desejada

	//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
	//³Inicializa a variável da linha inicial de procura.³
	//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
	If ValType(nStartLine) <> "N"
		nStartLine := 1
	EndIf
	
	//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
	//³Inicializa a variável da coluna inicial de procura.³
	//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
	If ValType(nStartCol) <> "N"
		nStartCol := 1
	EndIf	
	
	//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
	//³Se é para procurar desde o início.³
	//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
	If lInicio
		nStartLine	:= 1
		nStartCol	:= 1	
	EndIf

	//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
	//³Procura em todas as linhas e colunas pelo conteúdo solicitado.³
	//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
	For nCount := nStartLine To Len(oList:aArray)		
		For nCount2 := nStartCol To Len(oList:aArray[nCount]) - 1
			If ValType(oList:aArray[nCount][nCount2]) == "C"
				If Upper(AllTrim(cString)) $ Upper(AllTrim(oList:aArray[nCount][nCount2]))					
					oList:nAt := nCount
					oList:Refresh()
					nStartLine	:= nCount
					nStartCol	:= nCount2 + 1
					lAchou := .T.
					Exit
				EndIf
			EndIf
		Next

		//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
		//³Se já encontrou um resultado, saia.³
		//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
		If lAchou
			Exit
		Else
			nStartCol := 1
		EndIf		
	Next
Return lAchou
