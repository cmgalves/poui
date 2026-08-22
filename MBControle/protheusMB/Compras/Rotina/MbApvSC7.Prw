#Include "Totvs.ch"
#INCLUDE 'FWMVCDEF.CH'
User Function MbApvSC7()

oSize := FWDefSize():New(.T.)
oSize:AddObject("MASTER" ,100,100,.T.,.T.)
oSize:AddObject("TOP" ,100,010,.T.,.T.)
oSize:AddObject("BROWSER" ,100,040,.T.,.T.)
oSize:AddObject("BOTTON" ,100,050,.T.,.T.)
oSize:lLateral := .F.				
oSize:lProp := .T.
oSize:Process()

nAltura := oSize:aWindSize[3]/2

Private oBrwSC71
Private oBrwSC72
Private aBrwSC71
Private aBrwSC72

DEFINE MSDIALOG oDlg TITLE OemTOAnsi("Aprovação de Pedidos de Compras MB") PIXEL FROM 0,0 To oSize:aWindSize[3] ,oSize:aWindSize[4] OF oMainWnd

oPan1 := tPanel():New(001, 001, "Filtros", oDlg, , , , RGB(000,000,000), RGB(254,254,254),  oSize:aWindSize[4]/2, 40 )

oPan2 := tPanel():New(41, 001, "Pedidos", oDlg, , , , RGB(100,000,000), RGB(054,054,054),  nAltura-20, (oSize:aWindSize[3]/2) )

//oPan3 := tPanel():New(1+((oSize:aWindSize[3]/2)*0.6), 001, "Itens do Pedido", oDlg, , , , RGB(100,100,100), RGB(054,054,054),  oSize:aWindSize[4]/2, (oSize:aWindSize[3]/2) )
fBrwSC71()
//fBrwSC72()

ACTIVATE MSDIALOG oDlg CENTERED

Return()

Static Function fBrwSC71()

aBrwSC71 := fQrySC71()

If Type('oBrwSC71')=='U'
  @ 030, oSize:GetDimension("BROWSER","COLINI") LISTBOX oBrwSC71 Fields HEADER "Filial","Pedido","Fornecedor","Usuário","Aprovador","Emissão","Entrega","Itens","Total" SIZE oSize:GetDimension("BROWSER","COLEND"), nAltura OF oDlg PIXEL //ColSizes 10,10,20,50
EndIf

oBrwSC71:SetArray(aBrwSC71)
oBrwSC71:bLine := {|| {;
      aBrwSC71[oBrwSC71:nAt,1],;
      aBrwSC71[oBrwSC71:nAt,2],;
      aBrwSC71[oBrwSC71:nAt,3],;
      aBrwSC71[oBrwSC71:nAt,4],;
      aBrwSC71[oBrwSC71:nAt,5],;
      aBrwSC71[oBrwSC71:nAt,6],;
      aBrwSC71[oBrwSC71:nAt,7],;
      aBrwSC71[oBrwSC71:nAt,8],;
      aBrwSC71[oBrwSC71:nAt,9];
    }}
    // DoubleClick event
    //oWBrowse1:bLDblClick := {|| aWBrowse1[oWBrowse1:nAt,1] := !aWBrowse1[oWBrowse1:nAt,1],oWBrowse1:DrawSelect()}
    //oBrwSC71:bChange := { || aBrwSC72 :=  fBrwSC72() }

Return()

Static Function fBrwSC72()

// Insert items here
aBrwSC72 := fQrySC72()

If Type('oBrwSC72')=='U'
  @ nAltura*0.6, oSize:GetDimension("BROWSER","COLINI") LISTBOX oBrwSC72 Fields HEADER "Pedido","Ref.","Descrição","Qtd","Qtd. Entregue","Saldo","Preço","Total","Tx. Câmbio","Obs" SIZE oSize:GetDimension("BROWSER","COLEND"), (nAltura/2)-40 OF oDlg PIXEL
EndIf

  oBrwSC72:SetArray(aBrwSC72)
  oBrwSC72:bLine := {|| {;
        aBrwSC72[oBrwSC72:nAt,1],;
        aBrwSC72[oBrwSC72:nAt,2],;
        aBrwSC72[oBrwSC72:nAt,3],;
        aBrwSC72[oBrwSC72:nAt,4],;
        aBrwSC72[oBrwSC72:nAt,5],;
        aBrwSC72[oBrwSC72:nAt,6],;
        aBrwSC72[oBrwSC72:nAt,7],;
        aBrwSC72[oBrwSC72:nAt,8],;
        aBrwSC72[oBrwSC72:nAt,9],;
        aBrwSC72[oBrwSC72:nAt,10];
      }}
      // DoubleClick event
      //oWBrowse1:bLDblClick := {|| aWBrowse1[oWBrowse1:nAt,1] := !aWBrowse1[oWBrowse1:nAt,1],oWBrowse1:DrawSelect()}

Return()

Static Function fQrySC71()
 
Local cQuery := ""
Local cAlias := ""
Local aRet := {}

cQuery += "SELECT C7_FILIAL, C7_NUM,(SELECT A2_COD+A2_LOJA+' '+A2_NOME FROM SA2010 WHERE A2_FILIAL = '  ' AND A2_COD = C7_FORNECE AND A2_LOJA = C7_LOJA AND D_E_L_E_T_ =' ') FORNECEDOR, C7_USER, C7_APROV,MAX(C7_EMISSAO) EMISSAO, MAX(C7_DATPRF)ENTREGA,COUNT(C7_PRODUTO)ITENS, SUM(C7_TOTAL) TOTAL "
cQuery += "FROM SC7010 SC7 "
cQuery += "WHERE C7_FORNECE = '005571' AND SC7.D_E_L_E_T_ =' ' "
cQuery += "GROUP BY C7_FILIAL, C7_NUM, C7_FORNECE, C7_LOJA, C7_EMISSAO, C7_USER, C7_APROV "

cAlias := MpSysOpenQuery(cQuery)
While !(calias)->(Eof())
    aAdd(aRet,{(cAlias)->C7_FILIAL,;
            (cAlias)->C7_NUM,;
            (calias)->FORNECEDOR,;
            FwGetUserName((cAlias)->C7_USER),;
            FwGetUserName((cAlias)->C7_APROV),;
            Stod((cAlias)->EMISSAO),;
            sTod((calias)->ENTREGA),;
            (cAlias)->ITENS,;
            (cAlias)->TOTAL;
    })
    (cAlias)->(dbSkip())
EndDo
(cAlias)->(dbClosearea())

Return(aRet)

Static Function fQrySC72()

Local cQuery := ""
Local cAlias := ""
Local aRet := {{'','','','','','','','','',''}}
Local cFilSC7 := aBrwSC71[oBrwSC71:nAt,1]
Local cPedSC7 := aBrwSC71[oBrwSC71:nAt,2]


cQuery += "Select C7_NUM, C7_PRODUTO, C7_DESCRI, C7_QUANT, C7_QUJE, (C7_QUANT-C7_QUJE) SALDO, C7_PRECO, C7_TOTAL, C7_TXMOEDA,C7_OBS  FROM SC7010 WHERE C7_FILIAL = '"+cFilSC7+"' AND C7_NUM = '"+cPedSC7+"' AND D_E_L_E_T_ = ' '"
cAlias := MpSysOpenQuery(cQuery)
While !(calias)->(Eof())
    aRet := {}
    aAdd(aRet,{(cAlias)->C7_NUM,;
            (cAlias)->C7_PRODUTO,;
            (calias)->C7_DESCRI,;
            (calias)->C7_QUANT,;
            (calias)->C7_QUJE,;
            (cAlias)->SALDO,;
            (calias)->C7_PRECO,;
            (cAlias)->C7_TOTAL,;
            (cAlias)->C7_TXMOEDA,;
            (cAlias)->C7_OBS;
    })
    (cAlias)->(dbSkip())
EndDo
(cAlias)->(dbClosearea())

Return(aRet)
