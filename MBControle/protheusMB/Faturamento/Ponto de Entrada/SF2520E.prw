#include "Protheus.ch"
#include "rwmake.ch"
/*/
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
±±ÚÄÄÄÄÄÄÄÄÄÄÂÄÄÄÄÄÄÄÄÄÄÂÄÄÄÄÄÄÄÂÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÂÄÄÄÄÄÄÂÄÄÄÄÄÄÄÄÄÄ¿±±
±±³Fun‡„o    ³SF2520E   ³ Autor ³ ARM Campinas          ³ Data ³ dd/mm/aa ³±±
±±ÃÄÄÄÄÄÄÄÄÄÄÅÄÄÄÄÄÄÄÄÄÄÁÄÄÄÄÄÄÄÁÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÁÄÄÄÄÄÄÁÄÄÄÄÄÄÄÄÄÄ´±±
±±³Descri‡„o ³P.E. na exclusÆo de NF:									  ³±±
±±³          ³   - Deleta Mensagens NF (SZZ)    						  ³±±
±±ÃÄÄÄÄÄÄÄÄÄÄÅÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ´±±
±±³Uso       ³SigaFat                                                     ³±±
±±ÀÄÄÄÄÄÄÄÄÄÄÁÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ±±
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
ßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßß
/*/
User Function SF2520E()

	//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
	//³ Salva areas abertas                                          ³
	//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
	local _aArea    :=	GetArea()
	local _aAreaSZZ :=	SZZ -> (GetArea ())
	local _aAreaSC5 :=	SC5 -> (GetArea ())
	local _cMotCan 	:=	Space(50)   
	local xcObs 	:=	''
	local numPedido	:=	''   

	if CEMPANT != '01'
		RestArea (_aAreaSC5)
		RestArea (_aAreaSZZ)
		RestArea (_aArea)
		Return
	endif

	dbSelectArea("SZZ")
	dbSetOrder(1)
	dbSeek (xFilial ("SZZ") + "S" + SF2 -> F2_DOC + SF2 -> F2_SERIE + SF2 -> F2_CLIENTE + SF2 -> F2_LOJA)
	If Found()
		While !eof() .and. SZZ -> ZZ_FILIAL  == xFilial("SZZ");
		.and. SZZ -> ZZ_TIPODOC == "S";
		.and. SF2 -> F2_DOC     == SZZ -> ZZ_DOC ;
		.and. SF2 -> F2_SERIE   == SZZ->ZZ_SERIE ;
		.and. SF2 -> F2_CLIENTE == SZZ -> ZZ_CLIFOR ;
		.and. SF2 -> F2_LOJA    == SZZ -> ZZ_LOJA 
			RecLock("SZZ",.F.)
			dbDelete() 
			MsUnlock()
			dbSkip()
		End
	EndIf

	oFont20  := TFont():New("Arial",9,20,.T.,.T.,5,.T.,5,.T.,.F.)

	DEFINE MSDIALOG oDlg TITLE OemToAnsi("CANCELAMENTO NF") FROM 09,10 To 14,70 OF oMainWnd
	@ 011,030 SAY   OemToAnsi("Motivo")  SIZE 080,009 OF oDlg FONT oFont20 PIXEL
	@ 011,110 MSGET  _cMotCan	 		 SIZE 120,009 PICTURE "@!S20" OF oDlg FONT oFont20 PIXEL VALID !Empty(_cMotCan) 
	@ 026,200 BmpButton Type 1 ACTION Close(oDlg)

	ACTIVATE MSDIALOG oDlg CENTERED               

	If RecLock(" SF2",.F.)
		SF2->F2_ZMOTCAN := _cMotCan
		msUnLock()
	Endif

	/*
	dbSelectArea("SD2")
	dbSetOrder(3)
	dbSeek (xFilial ("SD2") +  SF2->F2_DOC + SF2->F2_SERIE + SF2->F2_CLIENTE + SF2->F2_LOJA)
	*/
	If !Empty(SF2->F2_XPEDIDO)
		dbSelectArea("SC5")
		dbSetOrder(1)
		dbSeek (xFilial ("SC5") +  SF2->F2_XPEDIDO)

		If RecLock("SC5",.F.)
			SC5->C5_TRANSP	:=	''
			SC5->C5_XCARGA	:=	''
			SC5->C5_ZCARGA := ''
			SC5->C5_ZDATFAT	:=	SF2->F2_EMISSAO
			SC5->C5_ZSTATUS := '60'
			SC5->C5_ZMENSTA := 'Nota Excluída'
			SC5->(msUnLock())
		Endif
	EndIf

	//Atualiza Status Cockpit
	RecLock('ZB8',.T.)
	Replace ZB8->ZB8_FILIAL With xFilial('ZB8')
	Replace ZB8->ZB8_NUM With SC5->C5_NUM
	Replace ZB8->ZB8_DATA With Date()
	Replace ZB8->ZB8_RESPON With Trim(UsrFullName())
	Replace ZB8->ZB8_HORA With Time()
	Replace ZB8->ZB8_MSG With "Nota Excluida (Cancelamento Faturamento)"
	MsUnlock('ZB8')

	/* Removido por Wheber em 18/09/2024
	xcObs := 'Nota Excluida'
	numPedido	:=	SF2->F2_XPEDIDO
	retornoProc	:=	TCSPEXEC("sp_Inclui_Status_Pedido", numPedido, '5', 'Z', 'prtheu', xcObs, 'OK')
	TCRefresh( 'PA3' )
	*/

	//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
	//³ Restaura Areas Abertas                                       ³
	//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
	RestArea (_aAreaSZZ)
	RestArea (_aArea)

Return .T.

User Function MA520SE1()
	
	Local Aarea := GetArea()
	Local nParc := 0
	
	dbSelectArea('SE1')
	dbSetOrder(1)
	
	If dbSeek(xFilial('SE1')+SF2->F2_SERIE+SF2->F2_DOC)
		While !(SE1->(Eof())) .And. SE1->E1_FILIAL+SE1->E1_PREFIXO+SE1->E1_NUM == xFilial('SE1')+SF2->F2_SERIE+SF2->F2_DOC
			
			If AllTrim(SE1->E1_PARCELA) == "1"
				RecLock('SE1',.F.)
				Replace SE1->E1_PARCELA With " "
				MsUnlock('SE1')
			EndIf
			
			nParc++
			
			If nParc>1
				RecLock('SE1',.F.)
				SE1->E1_XLINHAD := "Removido por "+FunName()
				SE1->(dbDelete())
				MsUnlock('SE1')
			EndIf
			
			SE1->(dbSkip())

		EndDo

	EndIf*/

	lSeek := SE1->(dbSeek(xFilial('SE1')+SF2->F2_SERIE+SF2->F2_DOC))
	
Return()
