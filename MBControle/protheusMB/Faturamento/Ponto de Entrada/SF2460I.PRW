#INCLUDE "PROTHEUS.CH"
#INCLUDE "totvs.ch"

/*=======================================================================================\
| Programa:     | SF2460I()                                         | Data: 01/05/2022   |
|========================================================================================|
| Cliente:      | PLASTICOS MB                                                           |
|========================================================================================|
| Resp.Cliente: | Denilson/Cris                        | Resp. :                         |
|========================================================================================|
| Uso:          | PE - Informacoes adicionais do doc. saï¿½da                            |
|========================================================================================|
| Autor:        | Tiago Stocco - OBIFY                                                   |
|========================================================================================| 
| Alteracoes:   | Brunno - 09/02/2026 - Add alteracao de data de entrega                 |
|               |                                                                        |
|               |                                                                        |
\=======================================================================================*/

User Function SF2460I()

Local aAreaAtual := FWGetArea()
Local dDataAtu := Date()

    // ---------------------------------------------------------------------------------
    // 2. NOVA ROTINA: Atualização da data de entrega 
    // ---------------------------------------------------------------------------------
    // Se o tipo de frete for CIF, pelo Remetente ou Terceiros e se a previsão de entrega for menor que a data atual

    If SF2->F2_TPFRETE $ "C;R;T;".And. SF2->F2_DTENTR <= dDataAtu
        //Atualiza a data de entrega, adicionando 7 dias
        RecLock("SF2", .F.)
            SF2->F2_DTENTR := DaySum(dDataAtu, 7)
        SF2->(MsUnlock())
    EndIf

    //Complemento de NF Saída
    If SF2->F2_EST =='EX'
        fCompNfe()
    ENDIF
    FWRestArea(aAreaAtual)
Return Nil

*------------------------*
Static Function fCompNfe()
*------------------------*

Private _cNumDE
Private _dDataDE
Private _cLocal
Private _cUF
Private _cCHCEMB
Static oDialogN
Static oSay1
Static oGet1
Static oSay2
Static oGet2
Static oSay3
Static oGet3
Static oSay4
Static oGet4
Static oSay5
Static oGet5

	_cUF       := Space(TamSx3("CDL_UFEMB")[1])
	_cLocal    := Space(TamSx3("CDL_LOCEMB")[1])
	_cNumDE    := Space(TamSx3("CDL_NUMDE")[1])
	_dDataDE   := Ctod(Space(8))
    _cCHCEMB   := Space(TamSx3("CDL_CHCEMB")[1])
	
	DEFINE MSDIALOG oDialogN TITLE "Inf. Adicionais:" FROM 000, 000  TO 380, 480 COLORS 0, 16777215 PIXEL
	
	aButtons := {}         
	EnchoiceBar(oDialogN, {|| GravaCDL() }, {||oDialogN:End()},,aButtons)
	
	@ 035, 003 GROUP oGroup1 TO 180, 230 PROMPT " Dados Complementares para Nota Fiscal Exportaçao " OF oDialogN COLOR 0, 16777215 PIXEL
	
	@ 055, 011 SAY oSay1 PROMPT OemToAnsi("UF de Embarque:" 	) SIZE 056, 007 OF oDialogN COLORS 0, 16777215 PIXEL
	@ 070, 011 SAY oSay2 PROMPT OemToAnsi("Local de Embarque:" 	) SIZE 075, 007 OF oDialogN COLORS 0, 16777215 PIXEL
	@ 085, 011 SAY oSay3 PROMPT OemToAnsi("Numero da DE:"	 	) SIZE 075, 007 OF oDialogN COLORS 0, 16777215 PIXEL    
	@ 100, 011 SAY oSay4 PROMPT OemToAnsi("Data da DE:" 		) SIZE 035, 007 OF oDialogN COLORS 0, 16777215 PIXEL
    @ 115, 011 SAY oSay5 PROMPT OemToAnsi("Num.Conhecimento:"	) SIZE 075, 007 OF oDialogN COLORS 0, 16777215 PIXEL
	@ 055, 125 MSGET oGet1 VAR _cUF 			SIZE 060, 010 OF oDialogN PICTURE "@! AA" 			COLORS 0, 16777215 PIXEL F3("12") VALID !Empty(_cUF)
	@ 070, 125 MSGET oGet2 VAR _cLocal 			SIZE 060, 010 OF oDialogN PICTURE "@!" 				COLORS 0, 16777215 PIXEL VALID !Empty(_cLocal)
	@ 085, 125 MSGET oGet3 VAR _cNumDE 			SIZE 060, 010 OF oDialogN PICTURE "@!" 				COLORS 0, 16777215 PIXEL 
	@ 100, 125 MSGET oGet4 VAR _dDataDE			SIZE 060, 010 OF oDialogN              				COLORS 0, 16777215 PIXEL 
    @ 115, 125 MSGET oGet5 VAR _cCHCEMB			SIZE 060, 010 OF oDialogN              				COLORS 0, 16777215 PIXEL 
	
    /*
	oGet5:bWhen := {|| _lExp }
	oGet6:bWhen := {|| _lExp }
	oGet7:bWhen := {|| _lExp }
	oGet8:bWhen := {|| _lExp }
    */
	ACTIVATE MSDIALOG oDialogN 

Return

//////////////////////////
Static Function GravaCDL()
//////////////////////////
Local aAreaSF2 := SF2->( FWGetArea() )

DbSelectArea("SA1")
Local aAreaSA1 := SA1->( FWGetArea() )
DbSetOrder(1)

DbSelectArea("SD2")
Local aAreaSD2 := SD2->( FWGetArea() )
DbSetOrder(3)
DbSeek(xFilial("SD2")+SF2->F2_DOC+SF2->F2_SERIE,.F.)
Begin Transaction
    Do While SD2->D2_FILIAL+SD2->D2_DOC+SD2->D2_SERIE == xFilial("SD2")+SF2->F2_DOC+SF2->F2_SERIE .And. SD2->(!Eof())
        
        SC6->( DbSetOrder(1) )
        
        If SC6->( DbSeek(xFilial("SC6") + SD2->D2_PEDIDO + SD2->D2_ITEMPV) )
            SA1->( DbSEtOrder(1) )
            SA1->( DbSeek(xFilial("SA1") + SD2->D2_CLIENTE + SD2->D2_LOJA, .T. ) )
            
            DbSelectArea("CDL")
            RecLock("CDL",.T.)
            CDL->CDL_FILIAL := xFilial("CDL")
            CDL->CDL_DOC	:= SD2->D2_DOC
            CDL->CDL_SERIE	:= SD2->D2_SERIE
            CDL->CDL_ESPEC	:= SF2->F2_ESPECIE
            CDL->CDL_CLIENT	:= SD2->D2_CLIENTE
            CDL->CDL_LOJA	:= SD2->D2_LOJA
            CDL->CDL_INDDOC	:= "2"
            CDL->CDL_NUMDE	:=  _cNumDE
            CDL->CDL_DTDE	:= _dDataDE
            CDL->CDL_NATEXP := "0"
            //CDL->CDL_DTREG	:= If(Empty(_dDataDE), 	SD2->D2_EMISSAO, _dDataDE)
            CDL->CDL_CHCEMB	:= _cCHCEMB
           // CDL->CDL_DTCHC	:= SD2->D2_EMISSAO
            //CDL->CDL_DTAVB	:= SD2->D2_EMISSAO
            CDL->CDL_TPCHC	:= "13"
            CDL->CDL_PAIS	:= SA1->A1_PAIS
            //CDL->CDL_NFEXP	:= SD2->D2_DOC
            //CDL->CDL_SEREXP := SD2->D2_SERIE
            //CDL->CDL_EMIEXP := SD2->D2_EMISSAO		
            CDL->CDL_UFEMB	:= _cUF
            CDL->CDL_LOCEMB	:= _cLocal
            CDL->CDL_ITEMNF	:= SD2->D2_ITEM
            CDL->CDL_PRODNF	:= SD2->D2_COD 	
            MsUnLock()
    EndIf
        DbSelectArea("SD2")
        DbSkip()
    
    Enddo
End Transaction
FWRestArea(aAreaSD2)
FWRestArea(aAreaSA1)
FWRestArea(aAreaSF2)

oDialogN:End()
Return (.T.)

