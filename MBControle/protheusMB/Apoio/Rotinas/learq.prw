#Include "protheus.ch"

User Function LeArq1()

Local cMascara  := "Todos os arquivos|."
Local cTitulo   := "Escolha o arquivo"
Local nMascpad  := 0
Local cDirini   := "\"
Local lSalvar   := .F. /*.T. = Salva || .F. = Abre*/
Local nOpcoes   := GETF_LOCALHARD
Local lArvore   := .F. /*.T. = apresenta o árvore do servidor || .F. = não apresenta*/
Local cType := "Arquivos CSV(*.txt) |*.txt|"	//"Arquivos CSV"
Private aItSol := {}
Private aCabSol := {}
Private lMsErroAuto := .F.

MsgRun("Preparando Ambiente","Dev" , { || RPCSetEnv( '01', '01', ,,,, {}) } ) 

cFile := cGetFile(  cType, cTitulo, nMascpad, 'C:\', lSalvar, nOpcoes, lArvore)

FT_FUSE(cFile)
FT_FGOTOP()

nLin := 0

nLinErr := 0
nSb1Err := 0
nDa1Inc := 0
cSb1Err := ''
cErro := ''
nLinArq := 0
aUpdTab := {}
nItem := 1

nLin := 0
nItem :=0

While !FT_FEOF() 

    nLin++
    nLinArq++
    nItem++
    cLinha := FT_FREADLN()

	While At(';;',cLinha) > 0
		cLinha := Replace(cLinha,';;',';   ;')
	EndDo    

    aInfo  := StrTokArr2( cLinha, ';' )
    aInfo[2] := AllTrim(aInfo[2])
    
    If len(ainfo)<>4 
        
        Conout('Linha errada')
        cErro += "Erro na Linha -> "+Transform(nLin,'@E 9,999')+Chr(13)+Chr(10)
        nLinErr++

    Else

        DbSelectArea('SB1')
        dbSetOrder(1)
        If dbSeek(xFilial('SB1')+aInfo[2])
            RecLock('SB1',.F.)
            Replace SB1->B1_ZRGCOM With aInfo[4]
            MsUnlock('SB1')
        EndIf
    /*  dbSelectArea('DA1')
        dbSetOrder(1)
        If dbSeek(xFilial('DA1')+'971'+aInfo[1])
            
            RecLock('DA1',.F.)
            Replace DA1->DA1_XPRALT With aInfo[2]
            Replace DA1->DA1_PRCVEN With aInfo[2]
            Replace DA1->DA1_XLOGAT With "Alterado via layout "+Dtoc(date())+' '+time()+' '+GetComputerName()+ ' Arquivo:'+ cFile
            MsUnlock('DA1')

        Else
 
            /*RecLock('DA1',.T.)
            Replace DA1->DA1_FILIAL With xFilial('DA1')
            Replace DA1->DA1_CODPRO With AllTrim(aInfo[1])
            Replace DA1->DA1_ITEM With StrZero(nItem,4)
            Replace DA1->DA1_CODTAB With '971'
            Replace DA1->DA1_PRCVEN With aInfo[2]
            Replace DA1->DA1_ATIVO With "1"
            Replace DA1->DA1_TPOPER with "4"
            Replace DA1->DA1_MOEDA With 1
            Replace DA1->DA1_XPRALT With aInfo[2]
            Replace DA1->DA1_XLOGAT With "Incluido via layout "+Dtoc(date())+' '+time()+' '+GetComputerName()+ ' Arquivo:'+ cFile
            MsUnlock('DA1')     

        EndIf*/

        //B1_EMAX
        //B1_LM
        //B1_ESTSEG
        //B1_EMIN 
        /*
        DbSelectArea('SB1')
        dbSetOrder(1)
        If dbSeek(xFilial('SB1')+aInfo[1])
            RecLock('SB1',.F.)
            Replace SB1->B1_EMAX With aInfo[2]
            Replace SB1->B1_LM With aInfo[3]
            Replace SB1->B1_ESTSEG With aInfo[4]
            Replace SB1->B1_EMIN With aInfo[5]
            MsUnlock('SB1')
        EndIf
        */
        /*
        aInfo[3] := Replace(aInfo[3],',','.')
        aInfo[3] := Val(aInfo[3])

        aInfo[4] := Replace(aInfo[4],',','.')
        aInfo[4] := Val(aInfo[4])
        */
        
        /*    nItem++
            dbSelectArea('DA1')
            DA1->(dbGoTop())
            dbSetOrder(1)
            
            If !dbSeek(xFilial('DA1')+'950'+AllTrim(aInfo[1]))
                RecLock('DA1',.T.)
                Replace DA1->DA1_FILIAL With xFilial('DA1')
                Replace DA1->DA1_CODPRO With AllTrim(aInfo[1])
                Replace DA1->DA1_ITEM With StrZero(nItem,4)
                Replace DA1->DA1_CODTAB With '950'
                Replace DA1->DA1_PRCVEN With aInfo[2]
                Replace DA1->DA1_ATIVO With "1"
                Replace DA1->DA1_TPOPER with "4"
                Replace DA1->DA1_MOEDA With 1
                MsUnlock('DA1')
            Else
                RecLock('DA1',.F.)
                Replace DA1->DA1_PRCVEN With aInfo[2]
                Msunlock('DA1')
            EndIf*/
        /*
        RecLock('SCT',.T.)    
        
        Replace SCT->CT_FILIAL With "01"
        Replace SCT->CT_DOC With '202412'
        Replace SCT->CT_SEQUEN With StrZero(nLin,3)
        Replace SCT->CT_DESCRI With "Meta Dezembro 2024"
        Replace SCT->CT_DATA With FirstDay(Date())
        Replace SCT->CT_VEND With aInfo[1]
        Replace SCT->CT_CATEGO With "000001"
        Replace SCT->CT_QUANT With aInfo[4]
        Replace SCT->CT_VALOR With aInfo[2]
        Replace SCT->CT_XVLRIMP With aInfo[3]
        Replace SCT->CT_MOEDA With 1
        Replace SCT->CT_MSBLQL with "2"
        Replace SCT->CT_XDTINI With FirstDay(Date())
        Replace SCT->CT_XDTFIM With LastDay(Date())
        Replace SCT->CT_XMC With aInfo[5]
        
        MsUnlock('SCT')
        */
        
        /*
        dbSelectArea('DA1')
        DA1->(dbGoTop())
        dbSetOrder(1)
        If !dbSeek(xFilial('DA1')+'943'+aInfo[1])
            RecLock('DA1',.T.)
            Replace DA1->DA1_FILIAL With xFilial('DA1')
            Replace DA1->DA1_CODPRO With aInfo[1]
            Replace DA1->DA1_ITEM With StrZero(nItem,4)
            Replace DA1->DA1_CODTAB With "943"
            Replace DA1->DA1_PRCVEN With aInfo[2]
            Replace DA1->DA1_ATIVO With "1"
            Replace DA1->DA1_TPOPER with "4"
            Replace DA1->DA1_MOEDA With 1
            
            MsUnlock('DA1')
            nItem++
        Else
            RecLock('DA1',.F.)
            Replace DA1->DA1_PRCVEN With aInfo[2]
            MsUnlock('DA1')
        EndIf
        */
        
        /*RecLock('SZ5',.T.)
        Replace SZ5->Z5_FILIAL With "02"
        Replace SZ5->Z5_TPOPE With aInfo[1]
        Replace SZ5->Z5_UF With aInfo[2]
        Replace SZ5->Z5_CALCSUF With aInfo[3]
        Replace SZ5->Z5_CONTRIB With aInfo[4]
        Replace SZ5->Z5_TIPOPV With aInfo[5]
        Replace SZ5->Z5_INSCR With aInfo[6]	
        Replace SZ5->Z5_PESSOA With aInfo[7]	
        Replace SZ5->Z5_SUFRAMA With aInfo[8]	
        Replace SZ5->Z5_NCM With aInfo[9]
        Replace SZ5->Z5_GRTRCLI With aInfo[10]	
        Replace SZ5->Z5_TPESSOA	With aInfo[11]
        Replace SZ5->Z5_TES	With aInfo[12]
        Replace SZ5->Z5_SIMPNAC With aInfo[13]
        Replace SZ5->Z5_OBSERV With "Importado via rotina automatica em "+Dtoc(Date())+' '+Time()
        MsUnlock('SZ5')*/

        /*dbSelectArea('SF7')
        dbSetOrder(1)
        If dbSeek(aInfo[1]+aInfo[2]+aInfo[3]+aInfo[4])
            RecLock('SF7',.F.)
            Replace SF7->F7_MARGEM With aInfo[5]
            MsUnlock('SF7')
        EndIf*/
            /*dbSelectArea('SB1')
            dbSetOrder(1)
            If dbSeek('02'+aInfo[1])

                dbSelectArea('SB2')
                dbSetOrder(1)
                If dbSeek('02'+SB1->B1_COD+'10')
                    RecLock('SB2',.F.)
                    Replace SB2->B2_QATU With aInfo[2]
                    MsUnlock('SB2')
                EndIf
            EndIf
            */
            //aAdd(aUpdTab,{'028',StrZero(Val(aInfo[1]),4),aInfo[2]})

    EndIf
    
   	FT_FSKIP()
  
EndDo
FT_FUSE()

/*
dbSelectArea('DA1')
dbSetOrder(1)
dbSeek(xFilial('DA1')+'028')
While !DA1->(Eof()) .And. DA1_CODTAB =="028"
    nPosTab := aScan(aUpdTab,{|x| x[2]== AllTrim(DA1->DA1_CODPRO)})
    If nPosTab > 0
        RecLock('DA1',.F.)
        Replace DA1->DA1_PRCVEN With aUpdTab[nPosTab][3]
        MsUnlock('DA1')
    Else
        RecLock('DA1',.F.)
        DA1->(dbDelete())
        MsUnlock('DA1')
    EndIf
    DA1->(dbSkip())
EndDo

If Len(aUpdTab)> 0
    nItem := 451
    For i := 1 To Len(aUpdTab)
        dbSelectArea('DA1')
        DA1->(dbGoTop())
        dbSetOrder(1)
        If !dbSeek(xFilial('DA1')+'028'+aUpdTab[i][2])
            RecLock('DA1',.T.)
            Replace DA1->DA1_FILIAL With xFilial('DA1')
            Replace DA1->DA1_CODPRO With aUpdTab[i][2]
            Replace DA1->DA1_ITEM With StrZero(nItem,4)
            Replace DA1->DA1_CODTAB With "028"
            Replace DA1->DA1_PRCVEN With aUpdTab[i][3]
            MsUnlock('DA1')
            nItem++
        EndIf

    Next i
EndIf*/

MsgInfo('Processo Concluido.')

Return()
