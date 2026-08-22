#Include "Protheus.ch"

User Function MbStatSC7()

Local oButton1
Local oGroup1
Local oGroup2
Local oSay1
Local oSay2
Private oComboBo1
Private nComboBo1 := 1
Private oGet1
Private cGet1 := "000000-Status Atual"
Private oMultiGe1
Private cMultiGe1 := Space(200)
Static oDlg

Private aStatus := FWGetSX5('ZD')
aComboSta := {}
aEval(aStatus,{|x| aAdd(aComboSta, x[3] + ' ' + Capital( x[4]) ) } )

cGet1 := SC7->C7_ZSTATUS+' '+Capital(Tabela('ZD',SC7->C7_ZSTATUS))
nPosAtu := aScan(aComboSta,{|x| SubStr(x,1,6)==SC7->C7_ZSTATUS})

  DEFINE MSDIALOG oDlg TITLE "Aprovacao Pedido "+SC7->C7_NUM FROM 000, 000  TO 500, 500 COLORS 0, 16777215 PIXEL

    @ 000, 001 GROUP oGroup1 TO 053, 249 PROMPT "Status Pedido" OF oDlg COLOR 0, 16777215 PIXEL
    @ 008, 002 SAY oSay1 PROMPT "Status Atual" SIZE 036, 007  OF oDlg COLORS 0, 16777215 PIXEL
    @ 015, 002 MSGET oGet1 VAR cGet1 SIZE 112, 010 When .F. OF oDlg COLORS 0, 16777215 PIXEL
    @ 029, 002 SAY oSay2 PROMPT "Status Destino" SIZE 074, 007 OF oDlg COLORS 0, 16777215 PIXEL
    @ 037, 003 MSCOMBOBOX oComboBo1 VAR nComboBo1 ITEMS aComboSta SIZE 111, 010 OF oDlg COLORS 0, 16777215 PIXEL
    @ 053, 001 GROUP oGroup2 TO 234, 249 PROMPT "Histórico" OF oDlg COLOR 0, 16777215 PIXEL
    @ 061, 004 GET oMultiGe1 VAR cMultiGe1 OF oDlg MULTILINE SIZE 242, 169 COLORS 0, 16777215 HSCROLL PIXEL
    @ 235, 205 BUTTON oButton1 PROMPT "Atualiza Status" SIZE 041, 012 OF oDlg ACTION (GrvStatus(), Odlg:End()) WHEN .T. PIXEL
    @ 235, 105 BUTTON oButton2 PROMPT "Histórico Pedido" SIZE 045, 012 OF oDlg ACTION (U_MBBRWZZJ()) WHEN .T. PIXEL

    oComboBo1:nAt := nPosAtu

  ACTIVATE MSDIALOG oDlg CENTERED

Return

Return()

Static Function GrvStatus()
    
    dbSelectArea('ZZJ')
    dbSetOrder(1)
    RecLock('ZZJ',.t.)
    Replace ZZJ->ZZJ_FILIAL With SC7->C7_FILIAL
    Replace ZZJ->ZZJ_PEDIDO With SC7->C7_NUM
    Replace ZZJ->ZZJ_STATOR With SC7->C7_ZSTATUS
    Replace ZZJ->ZZJ_STATDE With SubStr(aComboSta[oComboBo1:nAt],1,6)
    Replace ZZJ->ZZJ_USER With RetCodUsr()
    Replace ZZJ->ZZJ_DTREG With Date()
    Replace ZZJ->ZZJ_HRREG With Time()
    Replace ZZJ->ZZJ_OBS With cMultiGe1
    Replace ZZJ->ZZJ_ROTINA With FunName()
    Msunlock('ZZJ')
    UpdStSc7(SC7->C7_FILIAL+SC7->C7_NUM, SubStr(aComboSta[oComboBo1:nAt],1,6) )
    MsgInfo('<b>Status do pedido '+sc7->C7_NUM+' atualizado','Pedidos de Compras MB')

Return()

Static Function UpdStSc7(cKeySc7, cStatus)

Local aArea := GetArea()
dbSelectArea('SC7')
dbSetOrder(1)
If dbSeek(cKeySc7)
  While !SC7->(Eof()) .And. SC7->C7_FILIAL+SC7->C7_NUM == cKeySc7
    RecLock('SC7',.F.)
    Replace SC7->C7_ZSTATUS With cStatus
    MsUnlock('SC7')
    SC7->(dbSkip())
  EndDo
EndIf
RestArea(aArea)

Return()


User Function MbBrwZZJ()

Local oGet1
Local cGet1 := SC7->C7_NUM
Local oGet2
Local cGet2 := SC7->C7_ZSTATUS + ' ' + Capital(Tabela('ZD',SC7->C7_ZSTATUS))
Local oGetEmiss
Local cGetEmiss := SC7->C7_EMISSAO
Local oGetPed
Local cGetPed := "Define variable value"
Local oGroup1
Local oGroup2
Local oGroup4

Local oSay1
Local oSay2
Local oSay3
Local oSayPed
Static oDlg

Private oMultiObs
Private cMultiObs := ""

cFornece := SC7->C7_FORNECE+SC7->C7_LOJA+' '+RetField('SA2',1,xFilial('SA2')+SC7->C7_FORNECE+SC7->C7_LOJA,'A2_NOME')

  DEFINE MSDIALOG oDlg TITLE "Histórico pedido de compras "+SC7->C7_NUM FROM 000, 000  TO 680, 1050 COLORS 0, 16777215 PIXEL

    @ 002, 001 GROUP oGroup1 TO 054, 523 PROMPT "Dados Pedido" OF oDlg COLOR 0, 16777215 PIXEL
    @ 056, 000 GROUP oGroup2 TO 207, 523 PROMPT "Histórico" OF oDlg COLOR 0, 16777215 PIXEL
    @ 209, 000 GROUP oGroup4 TO 336, 523 PROMPT "Observações" OF oDlg COLOR 0, 16777215 PIXEL
    @ 009, 003 SAY oSayPed PROMPT "Pedido" SIZE 025, 007 OF oDlg COLORS 0, 16777215 PIXEL
    @ 017, 003 MSGET oGetPed VAR SC7->C7_NUM SIZE 040, 010 When .F. OF oDlg COLORS 0, 16777215 PIXEL
    @ 009, 050 SAY oSay1 PROMPT "Emissão" SIZE 025, 007 OF oDlg COLORS 0, 16777215 PIXEL
    @ 017, 050 MSGET oGetEmiss VAR SC7->C7_EMISSAO SIZE 060, 010 When .F. OF oDlg COLORS 0, 16777215 PIXEL
    @ 009, 117 SAY oSay2 PROMPT "Fornecedor" SIZE 029, 007 OF oDlg COLORS 0, 16777215 PIXEL
    @ 017, 117 MSGET oGet1 VAR cFornece SIZE 220, 010 When .F. OF oDlg COLORS 0, 16777215 PIXEL
    fWBrowse1()
    @ 031, 004 SAY oSay3 PROMPT "Status Atual" SIZE 031, 007 OF oDlg COLORS 0, 16777215 PIXEL
    @ 039, 004 MSGET oGet2 VAR cGet2 SIZE 140, 010 When .F. OF oDlg COLORS 0, 16777215 PIXEL
    @ 216, 001 GET oMultiObs VAR cMultiObs OF oDlg MULTILINE SIZE 519, 116 COLORS 0, 16777215 HSCROLL PIXEL

  ACTIVATE MSDIALOG oDlg CENTERED

Return

//------------------------------------------------
Static Function fWBrowse1()
//------------------------------------------------ 
Local oWBrowse1
Local aWBrowse1 := {}
Local calias := ""
Local cQuery := "SELECT ZZJ_STATOR, ZZJ_STATDE, ZZJ_USER, ZZJ_DTREG, ZZJ_OBS, ZZJ_HRREG, ZZJ_ROTINA, R_E_C_N_O_ REC"
cQuery += " FROM "+RetSqlName('ZZJ')+" WHERE ZZJ_FILIAL+ZZJ_PEDIDO = '"+SC7->C7_FILIAL+SC7->C7_NUM+"' AND D_E_L_E_T_ = ' ' ORDER BY R_E_C_N_O_ DESC"

cAlias := MpSysOpenQuery(cQuery)

If !(calias)->(Eof())
  While !(calias)->(Eof())

    aAdd(aWBrowse1,{Capital(FwGetUserName((cAlias)->ZZJ_USER)),stod((cAlias)->ZZJ_DTREG),(cAlias)->ZZJ_HRREG, (cAlias)->ZZJ_STATOR+' '+Capital(Tabela('ZD',(cAlias)->ZZJ_STATOR)), Capital((cAlias)->ZZJ_STATDE+' '+Tabela('ZD',(cAlias)->ZZJ_STATDE)), (calias)->REC})
    (cAlias)->(dbSkip())
  Enddo
Else
  Aadd(aWBrowse1,{"","","","","",0})
EndIF
(calias)->(dbCloseArea())
    @ 064, 002 LISTBOX oWBrowse1 Fields HEADER "Usuário","Data","Hora","Status Origem","Status Destino" SIZE 518, 139 OF oDlg PIXEL
    //@ 064, 002 LISTBOX oWBrowse1 Fields HEADER "Usuário","Data","Hora","Status Origem","Status Destino" SIZE 251, 167 OF oDlg PIXEL ColSizes 50,50
    oWBrowse1:SetArray(aWBrowse1)
    oWBrowse1:bLine := {|| {;
      aWBrowse1[oWBrowse1:nAt,1],;
      aWBrowse1[oWBrowse1:nAt,2],;
      aWBrowse1[oWBrowse1:nAt,3],;
      aWBrowse1[oWBrowse1:nAt,4],;
      aWBrowse1[oWBrowse1:nAt,5];
    }}
    // DoubleClick event
    //oWBrowse1:bLDblClick := {|| aWBrowse1[oWBrowse1:nAt,1] := !aWBrowse1[oWBrowse1:nAt,1],oWBrowse1:DrawSelect()}
    oWBrowse1:bChange := {|| UpdMsg(aWBrowse1[oWBrowse1:nAt,6])}

Return()


Static Function UpdMsg(nRecZZJ)

dbSelectAreA('ZZJ')
If nRecZZJ>0
  ZZJ->(dbgoto(nRecZZJ))
  cMultiObs := ZZJ->ZZJ_OBS
Else
  cMultiObs := ""
EndIf

oMultiObs:refresh()

Return()
