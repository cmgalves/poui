#include 'protheus.ch'
#include 'topconn.ch'

/*/{Protheus.doc} ZETQPA
Impressao de etiquetas de Produto Acabado (PA) - Valida Nivel 1 e Qtd na 2a UM
/*/
User Function ZETQPA()
    Local aParamOP  := {}
    Local aRetOP    := {}
    Local aParamEtq := {}
    Local aRetEtq   := {}
    
    Local cCodFil   := xFilial("SC2") 
    Local cOP       := Space(11) 
    Local cCodPA    := ""
    
    Local aTurnos   := {"01", "02", "03"}
    Local cTurno    := ""
    Local dDataProd := Date()
    Local nVolumes  := 0
    Local nQtdEtq   := 1
    
    Local cConfirmaPA := ""
    Local nI        := 0
    
    // --- CONFIGURACOES DE ARQUIVO E IMPRESSORA ---
    Local cArqLayout:= "\system\ZEBRA\etiqueta_pa.prn" 
    Local cPorta    := "\\MB000058\ZDesignerZT411" 
    
    Local cZPLBase  := ""
    Local cZPLItem  := ""
    Local cZPLPrint := ""
    Local nHandle   := 0
    
    Local cQuery    := ""
    Local cAliasQry := GetNextAlias()
    Local cArquivoTeste := ""

    // =======================================================================
    // TELA 1: Campo da OP (11 digitos) com Lupa (F3)
    // =======================================================================
    aAdd(aParamOP, {1, "OP Completa (11 dig.)", cOP, "@!" , "", "SC2", "", 50, .T.}) 
    
    If ParamBox(aParamOP, "Etiqueta PA - Selecione a Ordem", @aRetOP)
        
        cOP := PadR(AllTrim(aRetOP[1]), 11) 
        
        // Busca o PA e a Quantidade na 2a UM. O INNER JOIN garante que eh Nivel 1 (PA)
        cQuery := " SELECT SC2.C2_PRODUTO, SC2.C2_QTSEGUM FROM " + RetSqlName("SC2") + " SC2 "
        cQuery += " INNER JOIN " + RetSqlName("SB1") + " SB1 ON SB1.B1_FILIAL = '" + xFilial("SB1") + "' AND SB1.B1_COD = SC2.C2_PRODUTO AND SB1.D_E_L_E_T_ = ' ' "
        cQuery += " WHERE SC2.C2_FILIAL = '" + cCodFil + "' "
        cQuery += " AND SC2.C2_NUM = '" + SubStr(cOP, 1, 6) + "' "   
        cQuery += " AND SC2.C2_ITEM = '" + SubStr(cOP, 7, 2) + "' "  
        cQuery += " AND SC2.C2_SEQUEN = '" + SubStr(cOP, 9, 3) + "' " 
        cQuery += " AND SC2.D_E_L_E_T_ = ' ' "
        cQuery += " AND SB1.B1_TIPO = 'PA' " // <-- Trava de seguranca para Nivel 1
        
        TcQuery cQuery New Alias (cAliasQry)
        
        If !(cAliasQry)->(Eof())
            cCodPA   := AllTrim((cAliasQry)->C2_PRODUTO)
            nVolumes := (cAliasQry)->C2_QTSEGUM // Pega a qtd da 2a Unidade de Medida
        EndIf
        
        (cAliasQry)->(DbCloseArea())
        
        If Empty(cCodPA)
            MsgStop("OP Invalida. Verifique se a OP pertence a um Produto Acabado (PA) de Nivel 1.", "Aviso de Seguranca")
            Return
        EndIf
        
        // =======================================================================
        // TELA 2: Pede os dados de producao com Confirmacao do PA
        // =======================================================================
        cConfirmaPA := cCodPA // Joga o PA para variavel de tela
        
        // Campo 1 apenas exibe o PA para o almoxarife validar visualmente
        aAdd(aParamEtq, {1, "Produto Acabado" , cConfirmaPA, "@!"         , "", "", "", 50, .T.}) 
        aAdd(aParamEtq, {3, "Turno"           , 1          , aTurnos      , 50, "", .T.}) 
        aAdd(aParamEtq, {1, "Data da Producao", dDataProd  , ""           , "", "", "", 50, .T.})
        // Sugere o nVolumes do banco, mas permite edicao
        aAdd(aParamEtq, {1, "Volumes (2a UM)" , nVolumes   , "@E 99999.99", "", "", "", 50, .T.}) 
        aAdd(aParamEtq, {1, "Qtd de Etiquetas", nQtdEtq    , "9999"       , "", "", "", 50, .T.})
        
        If ParamBox(aParamEtq, "Conferencia de PA e Impressao (OP: " + cOP + ")", @aRetEtq)
            
            // aRetEtq[1] eh ignorado pois eh o codigo do PA exibido em tela
            cTurno    := aTurnos[aRetEtq[2]] 
            dDataProd := aRetEtq[3]
            nVolumes  := aRetEtq[4]
            nQtdEtq   := aRetEtq[5]
            
            If nVolumes <= 0
                MsgStop("A quantidade de volumes deve ser maior que zero.", "Atencao")
                Return
            EndIf

            cZPLBase := MemoRead(cArqLayout)
            If Empty(cZPLBase)
                MsgStop("Arquivo de layout nao encontrado: " + cArqLayout, "Erro")
                Return
            EndIf
            
            cZPLPrint := "~CT~~CD,~CC^~CT~" + CRLF 
            
            For nI := 1 To nQtdEtq
                
                cZPLItem := cZPLBase
                cZPLItem := StrTran(cZPLItem, "VAR_CODPROD", cCodPA)
                cZPLItem := StrTran(cZPLItem, "VAR_OP"     , AllTrim(cOP))
                cZPLItem := StrTran(cZPLItem, "VAR_TURNO"  , cTurno)
                cZPLItem := StrTran(cZPLItem, "VAR_DATA"   , DtoC(dDataProd))
                cZPLItem := StrTran(cZPLItem, "VAR_VOLUMES", Transform(nVolumes, "@E 99999.99"))
                cZPLItem := StrTran(cZPLItem, "VAR_BARRAS" , AllTrim(cOP))
                
                cZPLPrint += cZPLItem
            Next
            
            // =======================================================
            // 1. ENVIO ORIGINAL PARA A IMPRESSORA (COMENTADO)
            // =======================================================
            
            nHandle := fCreate(cPorta)
            If nHandle != -1
                fWrite(nHandle, cZPLPrint)
                fClose(nHandle)
                MsgInfo("Etiquetas enviadas para o Spooler com sucesso!", "Impresso")
            Else
                MsgStop("Falha ao comunicar com o Spooler.", "Erro")
            EndIf
            

            // =======================================================
            // 2. MODO DE TESTE LABELARY
            // =======================================================
            /*cArquivoTeste := GetTempPath() + "teste_etiqueta_pa.txt"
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
