#Include "Protheus.ch"

User Function MbImpPv01()

Local cMascara  := "Todos os arquivos|."
Local cTitulo   := "Escolha o arquivo"
Local nMascpad  := 0
Local cDirini   := "\"
Local lSalvar   := .F. /*.T. = Salva || .F. = Abre*/
Local nOpcoes   := GETF_LOCALHARD
Local lArvore   := .F. /*.T. = apresenta o árvore do servidor || .F. = não apresenta*/
Local cType := "Arquivos CSV(*.csv) |*.csv|"	//"Arquivos CSV"
Private aItSol := {}
Private aCabSol := {}
Private lMsErroAuto := .F.

cFile := cGetFile(  cType, cTitulo, nMascpad, 'C:\', lSalvar, nOpcoes, lArvore)

FT_FUSE(cFile)
FT_FGOTOP()

nLin := 0

nLin := 0
nItem :=0

While !FT_FEOF() 

    nLin++
    
    If nLin>1
        cLinha := FT_FREADLN()

	    While At(';;',cLinha) > 0
		    cLinha := Replace(cLinha,';;',';   ;')
	    EndDo    
        aProd  := StrTokArr2( cLinha, ';' )

        cCod := AllTrim(aProd[1])
        nQtd := Val(aProd[2])
        cTabela := AllTrim(aProd[3])
        nPrcven := Val(Replace(aProd[4],',','.'))

        //Adicionando item...
        _ni := Len(Acols)
	    n   := _ni 
        
        aAdd(aCols,Array(len(aHeader) + 1))
        
        aCols[_ni] 					:= Aclone(aCols[1])
	    aCols[_ni][Len(aHeader)+1]	:= .F.

        aCols[_ni,GDFieldPos("C6_PRODUTO")] := cCod
        aCols[_ni,GDFieldPos("C6_PRCVEN")]  := nPrcven
        aCols[_ni,GDFieldPos("C6_QTDVEN")]  := nQtd
        
        //GetDRefresh()

    EndIf

   	FT_FSKIP()
  
EndDo

FT_FUSE()

Return()
