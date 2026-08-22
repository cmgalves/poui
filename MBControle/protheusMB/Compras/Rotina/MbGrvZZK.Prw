#include "totvs.ch"

User Function MbGrvZZK()

Private aRet := Nil
Private aParamBox := {}

dbSelectArea('ZZK')
dbSetOrder(1)

aAdd(aParamBox,{6,"Buscar arquivo",Space(50),"","","",50,.T.,"Todos os arquivos (*.*) |*.*"})
// Tipo 6 -> File
//           [2]-Descricao
//           [3]-String contendo o inicializador do campo
//           [4]-String contendo a Picture do campo
//           [5]-String contendo a validacao
//           [6]-String contendo a validacao When
//           [7]-Tamanho do MsGet
//           [8]-Flag .T./.F. Parametro Obrigatorio ?
//           [9]-Texto contendo os tipos de arquivo, exemplo: "Arquivos .CSV |*.CSV"
//           [10]-Diretorio inicial do cGetFile
//           [11]-Número relativo a visualização, podendo ser por diretório ou por arquivo


aAdd(aParamBox,{11,"Descrição Arquivo","",".T.",".T.",.T.})

If ParamBox(aParamBox,"Anexos MB",@aRet)
    
    cFile := Trim(ExtractFile(MV_PAR01))
    cMsg := Trim(MV_PAR02)
    
    If !Empty(cFile)

        lSuccess := .F.
        nHandle := FOpen( MV_PAR01 )
        nTotalSize := FSeek( nHandle, 0, 2 )
        cEncode64 := ""
        
        If nTotalSize > 0
            
            FSeek( nHandle, 0 )
            cBuffer := Space(nTotalSize)
            nSizeRead := 0
            //MsgRun("Leitura Arquivo","Abrindo Arquivo " + cFile , { || nSizeRead := FRead( nHandle, @cBuffer, nTotalSize ) } ) 
            FWMsgRun(, { || nSizeRead := FRead( nHandle, @cBuffer, nTotalSize ) }, "Lendo Arquivo "+cfile, "Leitura do Arquivo local "+cfile)
            
            If nSizeRead == nTotalSize        
                lSuccess := .T.
                FWMsgRun(, {|| cEncode64 := ENCODE64( cBuffer ,,,.f. ) }, "Tratamento Arquivo", "Convertendo Informação do Arquivo "+cFile)
                fClose(nHandle)
                If FunName()=="MBPRODGER"

                    RecLock('ZZK',.T.)
                    Replace ZZK->ZZK_CODPRO With SB1->B1_COD
                    Replace ZZK->ZZK_HRCRIA With Time()
                    Replace ZZK->ZZK_DTCRIA With Date()
                    Replace ZZK->ZZK_DESCRI With MV_PAR02
                    Replace ZZK->ZZK_USER With RetCodUsr()
                    Replace ZZK->ZZK_NOMUSE With FwGetUserName(RetCodUsr())
                    Replace ZZK->ZZK_CONTEU With cEncode64
                    Replace ZZK->ZZK_NOMARQ With cFile
                    MsUnLock('ZZK')

                Else
                    nTpGrv := Aviso("Gravação de Arquivo", "O Arquivo refere-se a:", { "Pedido", "Item do Pedido" }, 1)
                    RecLock('ZZK',.T.)
                    Replace ZZK->ZZK_FILPED With xFilial('SC7')
                    Replace ZZK->ZZK_PEDIDO With SC7->C7_NUM
                    If nTpGrv == 2
                        Replace ZZK->ZZK_CODPRO With SC7->C7_PRODUTO
                    EndIf
                    Replace ZZK->ZZK_HRCRIA With Time()
                    Replace ZZK->ZZK_DTCRIA With Date()
                    Replace ZZK->ZZK_DESCRI With MV_PAR02
                    Replace ZZK->ZZK_USER With RetCodUsr()
                    Replace ZZK->ZZK_NOMUSE With FwGetUserName(RetCodUsr())
                    Replace ZZK->ZZK_CONTEU With cEncode64
                    Replace ZZK->ZZK_NOMARQ With cFile
                    MsUnLock('ZZK')

                EndIF
                
                Aviso("Gravação Arquivo", "Arquivo gravado com sucesso!", {"OK"}, 2, cFile)
            EndIf

        EndIf
    EndIf

Else
    MsgInfo('Rotina Cancelada')
EndIf

Return()
