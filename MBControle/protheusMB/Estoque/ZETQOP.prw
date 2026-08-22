#include 'protheus.ch'
#include 'topconn.ch'

/*/{Protheus.doc} ZETQOP
Impressao de etiquetas de OP (OP Unica 11 digitos, Grid Multipla e Qtd por Insumo)
/*/
User Function ZETQOP()
    Local aParamOP  := {}
    Local aRetOP    := {}
    
    Local cCodFil   := xFilial("SC2") 
    Local cOP       := Space(11) // Campo unico de 11 posicoes
    
    Local aLinhas   := {} 
    Local nI        := 0
    Local nMat      := 0
    Local nPosMat   := 1
    
    Local cMaquina  := Space(10)
    Local dDataSaida:= Date()
    
    Local cMatEscol := ""
    Local cPosEscol := ""
    Local nPesoEscol:= 0
    Local nQtdEscol := 0
    Local cLote     := ""
    Local cBarras   := ""
    
    Local oDlg, oBrw
    Local lConfirm  := .F.
    Local nQtdSel   := 0
    
    // --- CONFIGURACOES DE ARQUIVO E IMPRESSORA ---
    Local cArqLayout:= "\system\ZEBRA\etiqueta_op.prn" 
    Local cPorta    := "\\MB000058\ZDesignerZT411" 
    
    Local cZPLBase  := ""
    Local cZPLItem  := ""
    Local cZPLPrint := ""
    Local nHandle   := 0
    
    Local cQuery    := ""
    Local cAliasQry := GetNextAlias()
    Local cArquivoTeste := ""

    // =======================================================================
    // TELA 1: Campo unico de 11 digitos com Lupa (F3) para a SC2
    // =======================================================================
    aAdd(aParamOP, {1, "OP Completa (11 dig.)", cOP, "@!" , "", "SC2", "", 50, .T.}) 
    
    If ParamBox(aParamOP, "Etiqueta OP - Selecione a Ordem", @aRetOP)
        
        // Garante que a string tera 11 posicoes formatadas
        cOP := PadR(AllTrim(aRetOP[1]), 11) 
        
        cQuery := " SELECT DISTINCT MATERIAIS FROM ( "
        cQuery += " SELECT C2_PRODUTO AS MATERIAIS FROM " + RetSqlName("SC2") + " SC2 "
        cQuery += " WHERE SC2.C2_FILIAL = '" + cCodFil + "' "
        cQuery += " AND SC2.C2_NUM = '" + SubStr(cOP, 1, 6) + "' "   
        cQuery += " AND SC2.C2_ITEM = '" + SubStr(cOP, 7, 2) + "' "  
        cQuery += " AND SC2.C2_SEQUEN = '" + SubStr(cOP, 9, 3) + "' " 
        cQuery += " AND SC2.D_E_L_E_T_ = ' ' "
        cQuery += " UNION "
        cQuery += " SELECT D4_COD AS MATERIAIS FROM " + RetSqlName("SD4") + " SD4 "
        cQuery += " WHERE SD4.D4_FILIAL = '" + xFilial("SD4") + "' "
        cQuery += " AND SD4.D4_OP = '" + cOP + "' " 
        cQuery += " AND SD4.D_E_L_E_T_ = ' ' "
        cQuery += " ) AS TBL ORDER BY MATERIAIS "
        
        TcQuery cQuery New Alias (cAliasQry)
        
        // Preenche a Grade com o Contador Dinâmico de Posição (01, 02, 03...)
        While !(cAliasQry)->(Eof())
            aAdd(aLinhas, { .F., StrZero(nPosMat, 2), AllTrim((cAliasQry)->MATERIAIS), 0.00, 1 })
            nPosMat++
            (cAliasQry)->(DbSkip())
        EndDo
        (cAliasQry)->(DbCloseArea())
        
        If Len(aLinhas) == 0
            MsgStop("Nenhum material encontrado para a OP Completa: " + cOP, "Aviso")
            Return
        EndIf
        
        // =======================================================================
        // TELA 2: CUSTOM DIALOG COM GRADE
        // =======================================================================
        DEFINE MSDIALOG oDlg TITLE "Central de Impressão OP: " + cOP FROM 0,0 TO 400,600 PIXEL STYLE DS_MODALFRAME
        
        @ 10, 10 SAY "Maquina:" SIZE 30, 10 OF oDlg PIXEL
        @ 10, 40 GET cMaquina SIZE 60, 10 OF oDlg PIXEL
        
        @ 10, 120 SAY "Data Saida:" SIZE 40, 10 OF oDlg PIXEL
        @ 10, 160 GET dDataSaida SIZE 50, 10 OF oDlg PIXEL
        
        @ 30, 10 SAY "DE UM DUPLO CLIQUE NO MATERIAL ABAIXO PARA INFORMAR O PESO E A QUANTIDADE:" SIZE 280, 10 OF oDlg PIXEL COLOR CLR_HRED
        
        oBrw := TCBrowse():New( 45, 10, 280, 115,, {"Imp.","Pos.","Material","Peso (Kg)","Qtd Etq."}, {30,30,120,60,50}, oDlg,,,,,,,,,,,,.F.,,.T.,,.F.,,, )
        oBrw:SetArray(aLinhas)
        oBrw:bLine := {|| { IIf(aLinhas[oBrw:nAt,1], "[ X ]", "[   ]"), aLinhas[oBrw:nAt, 2], aLinhas[oBrw:nAt, 3], Transform(aLinhas[oBrw:nAt, 4], "@E 99,999.99"), cValToChar(aLinhas[oBrw:nAt, 5]) } }
        
        oBrw:bLDblClick := {|| ZPEdita(oBrw, aLinhas) }
        
        @ 175, 190 BUTTON "Imprimir" SIZE 45, 15 ACTION (lConfirm := .T., oDlg:End()) OF oDlg PIXEL
        @ 175, 240 BUTTON "Cancelar" SIZE 45, 15 ACTION (lConfirm := .F., oDlg:End()) OF oDlg PIXEL
        
        ACTIVATE MSDIALOG oDlg CENTERED
        // =======================================================================
        
        If lConfirm
            
            For nMat := 1 To Len(aLinhas)
                If aLinhas[nMat, 1] == .T.
                    nQtdSel++
                EndIf
            Next
            
            If nQtdSel == 0
                MsgStop("Nenhum material foi marcado para impressao com peso valido.", "Atencao")
                Return
            EndIf

            cZPLBase := MemoRead(cArqLayout)
            If Empty(cZPLBase)
                MsgStop("Arquivo de layout nao encontrado: " + cArqLayout, "Erro")
                Return
            EndIf
            
            cZPLPrint := "~CT~~CD,~CC^~CT~" + CRLF 
            
            For nMat := 1 To Len(aLinhas)
                
                If aLinhas[nMat, 1] == .T. 
                    cPosEscol  := aLinhas[nMat, 2] 
                    cMatEscol  := aLinhas[nMat, 3] 
                    nPesoEscol := aLinhas[nMat, 4] 
                    nQtdEscol  := aLinhas[nMat, 5] 
                    
                    // Lote = Data + OP (11)
                    cLote := DtoS(dDataSaida) + AllTrim(cOP)
                    
                    // Codigo de Barras = OP (11) + Posicao do Insumo (2) = 13 digitos
                    cBarras := AllTrim(cOP) + cPosEscol
                    
                    // Loop baseado na quantidade informada no Duplo Clique
                    For nI := 1 To nQtdEscol
                        
                        cZPLItem := cZPLBase
                        cZPLItem := StrTran(cZPLItem, "VAR_OP", AllTrim(cOP))
                        cZPLItem := StrTran(cZPLItem, "VAR_MAQ", AllTrim(cMaquina))
                        cZPLItem := StrTran(cZPLItem, "VAR_MAT", cMatEscol)
                        cZPLItem := StrTran(cZPLItem, "VAR_PESO", Transform(nPesoEscol, "@E 99999.99"))
                        cZPLItem := StrTran(cZPLItem, "VAR_LOTE", cLote)
                        cZPLItem := StrTran(cZPLItem, "VAR_BARRAS", cBarras)
                        
                        cZPLPrint += cZPLItem
                    Next
                EndIf
                
            Next
            
            // =======================================================
            // 1. ENVIO ORIGINAL PARA A IMPRESSORA (COMENTADO)
            // =======================================================
            
            nHandle := fCreate(cPorta)
            If nHandle != -1
                fWrite(nHandle, cZPLPrint)
                fClose(nHandle)
                MsgInfo("Lote de etiquetas enviado para o Spooler com sucesso!", "Impresso")
            Else
                MsgStop("Falha ao comunicar com o Spooler.", "Erro")
            EndIf
            

            // =======================================================
            // 2. MODO DE TESTE LABELARY
            // =======================================================
           /* cArquivoTeste := GetTempPath() + "teste_etiqueta_op.txt"
            nHandle := fCreate(cArquivoTeste)
            
            If nHandle != -1
                fWrite(nHandle, cZPLPrint)
                fClose(nHandle)
                
                ShellExecute("Open", cArquivoTeste, "", "", 1)
                MsgInfo("TXT gerado para teste no Labelary!", "Sucesso")
            Else
                MsgStop("Falha ao criar o arquivo de teste.", "Erro")
            EndIf
            // =======================================================
            */
            
        EndIf
    EndIf
    
Return

/*/{Protheus.doc} ZPEdita
Abre tela de digitacao de Peso e Quantidade no duplo clique
/*/
Static Function ZPEdita(oBrw, aLinhas)
    Local aParEdit := {}
    Local aRetEdit := {}
    Local nPesoAtu := aLinhas[oBrw:nAt, 4] 
    Local nQtdAtu  := aLinhas[oBrw:nAt, 5] 
    
    aAdd(aParEdit, {1, "Peso Bruto (Kg)" , nPesoAtu, "@E 99999.99", "", "", "", 50, .T.})
    aAdd(aParEdit, {1, "Qtd de Etiquetas", nQtdAtu , "9999"       , "", "", "", 50, .T.})
    
    If ParamBox(aParEdit, "Detalhes do Material: " + aLinhas[oBrw:nAt, 3], @aRetEdit)
        
        aLinhas[oBrw:nAt, 4] := aRetEdit[1] 
        aLinhas[oBrw:nAt, 5] := aRetEdit[2] 
        
        If aRetEdit[1] > 0 .And. aRetEdit[2] > 0
            aLinhas[oBrw:nAt, 1] := .T.
        Else
            aLinhas[oBrw:nAt, 1] := .F. 
        EndIf
        
        oBrw:Refresh() 
    EndIf
Return
