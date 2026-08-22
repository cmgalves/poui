#Include "Totvs.ch"
#Include "FILEIO.CH"

User Function MbBrwZZK()                        

Local oButton1
Local oButton2
Local oGroup1

Private oBrwZZK
Private aFilesZZK := {}

Static oDlg

  DEFINE MSDIALOG oDlg TITLE "Arquivos Pedido" FROM 000, 000  TO 390, 1050 COLORS 0, 16777215 PIXEL

    @ 001, 001 GROUP oGroup1 TO 176, 525 PROMPT "Arquivos" OF oDlg COLOR 0, 16777215 PIXEL
    fBrwZZK()
    @ 179, 484 BUTTON oButton1 PROMPT "Abrir" SIZE 037, 012 OF oDlg ACTION fOpenFile() PIXEL
    @ 179, 437 BUTTON oButton2 PROMPT "Inserir Arquivo" SIZE 043, 012 OF oDlg ACTION( U_MbGrvZZK(),fBrwZZK()) PIXEL

  ACTIVATE MSDIALOG oDlg CENTERED

Return


Static Function fBrwZZK()

    aFilesZZK := {}
    If FunName() == "MBPRODGER" .Or. FunName() == "MATA010"
      
      dbSelectArea('ZZK')
      dbSetOrder(2)
      If dbSeek(xFilial('ZZK')+SB1->B1_COD)
          While !ZZK->(Eof()) .And. ZZK->ZZK_FILIAL+ZZK->ZZK_CODPRO == xFilial('ZZK')+SB1->B1_COD
              aAdd(aFilesZZK,{ZZK->ZZK_DESCRI,ZZK->ZZK_NOMARQ, ZZK->ZZK_PEDIDO, ZZK->ZZK_CODPRO, dtoc(ZZK_DTCRIA)+" "+ZZK_HRCRIA, ZZK->ZZK_NOMUSE, ZZK->(Recno())})
              ZZK->(dbSkip())
          Enddo
      Else
          aAdd(aFilesZZK,{ '','','','','','','' } )
      EndIf

    Else
    
      dbSelectArea('ZZK')
      dbSetOrder(1)
      If dbSeek(xFilial('ZZK')+SC7->C7_FILIAL+SC7->C7_NUM)
          While !ZZK->(Eof()) .And. ZZK->ZZK_FILIAL+ZZK->ZZK_FILPED+ZZK->ZZK_PEDIDO == xFilial('ZZK')+SC7->C7_FILIAL+SC7->C7_NUM
              aAdd(aFilesZZK,{ZZK->ZZK_DESCRI,ZZK->ZZK_NOMARQ, ZZK->ZZK_PEDIDO, ZZK->ZZK_CODPRO, dtoc(ZZK_DTCRIA)+" "+ZZK_HRCRIA, ZZK->ZZK_NOMUSE, ZZK->(Recno())})
              ZZK->(dbSkip())
          Enddo
      Else
          aAdd(aFilesZZK,{ '','','','','','','' } )
      EndIf

    EndIf

    If Type('oBrwZZK') == 'U'
        @ 009, 002 LISTBOX oBrwZZK Fields HEADER "Descrição","Arquivo","Pedido","Produto","Criado Em","Usuario","Registro" SIZE 520, 163 OF oDlg PIXEL ColSizes 100,100,50,50,50,50
    EndIf

    oBrwZZK:SetArray(aFilesZZK)
    oBrwZZK:bLine := {|| {;
      aFilesZZK[oBrwZZK:nAt,1],;
      aFilesZZK[oBrwZZK:nAt,2],;
      aFilesZZK[oBrwZZK:nAt,3],;
      aFilesZZK[oBrwZZK:nAt,4],;
      aFilesZZK[oBrwZZK:nAt,5],;
      aFilesZZK[oBrwZZK:nAt,6],;
      aFilesZZK[oBrwZZK:nAt,7];
    }}
    
    // DoubleClick event
    oBrwZZK:bLDblClick := {|| fOpenFile(), oBrwZZK:DrawSelect()}

Return()

Static Function fOpenFile()

Local cTempPath := '\_tmp\' //GetTempPath()
Private cConteudo := ""

dbSelectArea('ZZK')

ZZK->(dbGoto(aFilesZZK[oBrwZZK:nAt,7]))

cNomearq := AllTrim(Trim(ZZK->ZZK_NOMARQ))

Processa( { || cConteudo := Decode64(ZZK->ZZK_CONTEU) }, 'Convertendo Arquivo', 'Aguarde...', .F. )

nArqFull := fCreate( cTempPath+cNomeArq,FC_NORMAL,,.f. )

Processa( { || fWrite( nArqFull,cConteudo ) }, 'Gerando Arquivo', 'Aguarde...', .F. )

fClose( nArqFull )

//shellExecute("Open", cTempPath+cNomeArq,'', cTempPath, 1 )
Makedir('c:\Download')
CpyS2T( "\_tmp\"+cNomeArq, "C:\Download" )
shellExecute("Open", "C:\Download\"+cNomeArq,'',"" , 1 )

fErase(cTempPath+cNomeArq)

Return()
