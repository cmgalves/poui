#include 'protheus.ch'
#include 'topconn.ch'

/*/{Protheus.doc} ZETQALMOX
Impressao de etiquetas com leitura de layout externo (.PRN) e Data Completa no Lote (MODO TESTE)
/*/
User Function ZETQALMOX()
    Local aParamBox := {}
    Local aRet      := {}
    Local cCodFil   := xFilial("SD1") 
    Local cPedido   := Space(6)
    Local nSeqIni   := 1
    Local nSeqFim   := 1
    
    Local cNumNF    := ""
    Local cSerie    := ""
    Local cFornece  := ""
    Local cLoja     := ""
    Local dDataRec  := CtoD("")
    Local cLote     := ""
    
    // --- CONFIGURACOES DE ARQUIVO E IMPRESSORA ---
    Local cArqLayout:= "\system\ZEBRA\recebimento.prn" 
    Local cPorta    := "\\MB000058\ZDesignerZT411" 
    
    Local cZPLBase  := ""
    Local cZPLItem  := ""
    Local cZPLPrint := ""
    Local nHandle   := 0
    Local nI        := 0
    
    Local cQuery    := ""
    Local cAliasSD1 := GetNextAlias()
    
    // Variavel adicionada para o modo de teste
    Local cArquivoTeste := "" 

    aAdd(aParamBox, {1, "Numero do Pedido", cPedido, "@!"  , "", "SC7", "", 50, .T.}) 
    aAdd(aParamBox, {1, "Seq. Inicial"    , nSeqIni, "9999", "", ""   , "", 50, .T.})
    aAdd(aParamBox, {1, "Seq. Final"      , nSeqFim, "9999", "", ""   , "", 50, .T.})
    
    If ParamBox(aParamBox, "Impressao de Etiquetas - Recebimento", @aRet)
        
        cPedido  := PadL(AllTrim(aRet[1]), 6, "0") 
        nSeqIni  := aRet[2]
        nSeqFim  := aRet[3]
        
        If nSeqFim < nSeqIni
            MsgStop("A sequencia final deve ser maior ou igual a inicial.", "Atencao")
            Return
        EndIf

        cQuery := " SELECT D1_DOC, D1_SERIE, D1_FORNECE, D1_LOJA "
        cQuery += " FROM " + RetSqlName("SD1") + " SD1 "
        cQuery += " WHERE SD1.D1_FILIAL = '" + cCodFil + "' "
        cQuery += " AND SD1.D1_PEDIDO = '" + cPedido + "' "
        cQuery += " AND SD1.D_E_L_E_T_ = ' ' " 
        
        TcQuery cQuery New Alias (cAliasSD1)
        
        If !(cAliasSD1)->(Eof())
            
            cNumNF   := (cAliasSD1)->D1_DOC
            cSerie   := (cAliasSD1)->D1_SERIE
            cFornece := (cAliasSD1)->D1_FORNECE
            cLoja    := (cAliasSD1)->D1_LOJA
            
            (cAliasSD1)->(DbCloseArea()) 
            
            DbSelectArea("SF1")
            SF1->(DbSetOrder(1)) 
            
            If SF1->(DbSeek(cCodFil + cNumNF + cSerie + cFornece + cLoja))
                dDataRec := SF1->F1_DTDIGIT 
            Else
                MsgStop("O Pedido " + cPedido + " possui itens, mas o cabecalho da NF nao existe.", "Erro")
                Return
            EndIf
            
            cZPLBase := MemoRead(cArqLayout)
            
            If Empty(cZPLBase)
                MsgStop("Arquivo de layout nao encontrado ou vazio no caminho: " + cArqLayout, "Erro de Layout")
                Return
            EndIf
            
            cZPLPrint := "~CT~~CD,~CC^~CT~" + CRLF 
            
            For nI := nSeqIni To nSeqFim
                // Novo formato do Lote (16 digitos): Data completa (8) + Pedido (6) + Seq (2)
                cLote := DtoS(dDataRec) + AllTrim(cPedido) + StrZero(nI, 2)
                
                cZPLItem := cZPLBase
                cZPLItem := StrTran(cZPLItem, "VAR_NF", AllTrim(cNumNF))
                cZPLItem := StrTran(cZPLItem, "VAR_DATA", DtoC(dDataRec))
                cZPLItem := StrTran(cZPLItem, "VAR_LOTE", cLote)
                
                cZPLPrint += cZPLItem
            Next
            
            // =======================================================
            // 1. ENVIO ORIGINAL PARA A IMPRESSORA
            // =======================================================
            
            nHandle := fCreate(cPorta)
            If nHandle != -1
                fWrite(nHandle, cZPLPrint)
                fClose(nHandle)
                
                MsgInfo("Foram enviadas " + cValToChar((nSeqFim - nSeqIni) + 1) + " etiquetas para a impressora.", "Sucesso")
            Else
                MsgStop("Falha ao comunicar com a impressora no caminho: " + cPorta, "Erro de Spooler")
            EndIf
            

            // =======================================================
            // 2. MODO DE TESTE (GERA ARQUIVO TXT)
            // =======================================================
           // cArquivoTeste := GetTempPath() + "teste_etiqueta.txt"
           // nHandle := fCreate(cArquivoTeste)
            
           // If nHandle != -1
           //     fWrite(nHandle, cZPLPrint)
           //     fClose(nHandle)
                
                // Abre o arquivo TXT na tela do seu Windows automaticamente
           //     ShellExecute("Open", cArquivoTeste, "", "", 1)
                
            //   MsgInfo("Arquivo gerado com sucesso para teste no Labelary!", "Sucesso")
         //   Else
        //        MsgStop("Falha ao criar o arquivo de teste.", "Erro")
        //    EndIf
            // =======================================================
            
        Else
            (cAliasSD1)->(DbCloseArea())
            MsgStop("Nenhuma Nota Fiscal de entrada encontrada atrelada ao Pedido " + cPedido + ".", "Aviso")
        EndIf
    EndIf
    
Return
