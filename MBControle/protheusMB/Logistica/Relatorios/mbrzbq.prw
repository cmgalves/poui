#Include "Protheus.Ch"
#INCLUDE "FWPrintSetup.ch"
#INCLUDE "RPTDEF.CH"
#INCLUDE "totvs.ch"
#DEFINE	 TAM_A4 9			//A4     	210mm x 297mm  620 x 876

/*/{Protheus.doc} ISRSAC001
Relatorio para emissao de protocolos (Sac)
@type function
@version 
@author wheber
@since 12/05/2020
@return return_type, return_description
/*/

User Function MBRZBQ()

Local cAlias := ''

lAdjustToLegacy := .F. 
lDisableSetup   := .F.
aInfo           := {}
aItens          := {}
aTabs           := {}
aPrint          := {}
cDirPDF         :=  GetTempPath()

cTime := Replace(Time(),':','')

Private fLucida08  := TFont():New("Lucida Console"	,, 8  ,,.F.)
Private fTimNew07  := TFont():New("Times New Roman",07,07,,.T.,,,,.T.,.F.)
Private fTimNew10  := TFont():New("Times New Roman",10,10,,.T.,,,,.T.,.F.)
Private fTimNew12  := TFont():New("Times New Roman",12,12,,.T.,,,,.T.,.F.)
Private fTimNew14  := TFont():New("Times New Roman",14,14,,.T.,,,,.T.,.F.)
Private fTahoma09  := TFont():New('Tahoma'		  ,09,09,,.F.,,,,.T.,.F.)
Private fTahoma7   := TFont():New('Tahoma'		  ,07,07,,.F.,,,,.T.,.F.)
Private fTahoma12  := TFont():New('Tahoma'		  ,12,12,,.T.,,,,.T.,.F.)
Private fTahomaB   := TFont():New('Tahoma'		  ,09,09,,.T.,,,,.T.,.F.)
Private fTahomaB7  := TFont():New('Tahoma'		  ,07,07,,.T.,,,,.T.,.F.)
Private fTahomaN   := TFont():New('Tahoma'		  ,09,09,,.F.,,,,.T.,.F.)
Private fTahomaBI  := TFont():New('Tahoma'		  ,09,09,,.T.,,,,.T.,.T.)
Private fTahomaB7  := TFont():New('Tahoma'		  ,07,07,,.T.,,,,.T.,.F.)
Private fTahomaB12 := TFont():New('Tahoma'		  ,12,12,,.T.,,,,.T.,.F.)
Private fCalibri1  := TFont():New("Calibri",,019,,.F.,,,,,.F.,.F.)
Private fCalibri9  := TFont():New("Calibri",,09,,.F.,,,,,.F.,.F.)
Private fCalibri12 := TFont():New("Calibri",,12,,.F.,,,,,.F.,.F.)
Private oPrint     := FWMSPrinter():New('CARGAMB_' + cTime + ".rel", IMP_PDF, lAdjustToLegacy, , lDisableSetup)

Private nPedidos := 0
Private nVolume  := 0
Private nCub     := 0
Private nPeso    := 0
Private nLimite  := 570
Private lFirst   := .T.

Private cNumZBQ := ZBQ->ZBQ_NUM

Private cSeq :=''
Private cSeqPad := ''
Private aSeq := {}
Private lSeq := .F.

//Tratamento para sequenciuamentos...
FiltSeq()
If lSeq

    If f_Opcoes( @cSeq ,; //Variavel de Retorno
                 "Sequencia de Embarque para Impressao" ,; //Titulo da Coluna com as opcoes
                 @aSeq ,; //Opcoes de Escolha (Array de Opcoes)
                 cSeqPad ,; //String de Opcoes para Retorno
                 NIL ,; //Nao Utilizado
                 NIL ,; //Nao Utilizado
                 .F. ,; //Se a Selecao sera de apenas 1 Elemento por vez
                 3 ,; //Tamanho da Chave
                 Len(aSeq) ,; //No maximo de elementos na variavel de retorno
                 .T. ,; //Inclui Botoes para Selecao de Multiplos Itens
                 .F. ,; //Se as opcoes serao montadas a partir de ComboBox de Campo ( X3_CBOX )
                 NIL ,; //Qual o Campo para a Montagem do aOpcoes
                 .T. ,; //Nao Permite a Ordenacao
                 .F. ,; //Nao Permite a Pesquisa    
                 .T. ,; //Forca o Retorno Como Array
                 Nil ; //Consulta F3    
                )
    EndIf
Endif
//
cFiltSeq := ''
If !Empty(cSeq)
    For s := 1 To Len(cSeq)
        cFiltSeq += cSeq[s]+'/'
    Next s
EndIf
Private cAliasZBQ := GetNextAlias()
SelItens()

oPrint:SetResolution(72)
oPrint:SetLandscape()
oPrint:SetPaperSize(DMPAPER_A4)
oPrint:SetMargin(10,10,10,10) // nEsquerda, nSuperior, nDireita, nInferior 
oPrint:cPathPDF := GetTempPath() // Caso seja utilizada impressão em IMP_PDF

cFilePrint := cDirPDF+ ZBQ->ZBQ_NUM + cTime + '.PD_'
cArqPdf    := ZBQ->ZBQ_NUM + cTime + '.PDF'
cFilePdf   := cDirPDF+ZBQ->ZBQ_NUM + cTime + '.PDF'

//oPrint:Setup()

nLinIni := 10
nColIni := 10
nLinFim := 550
nColFim := 825

//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
//³ Inicia nova pagina. 												³
//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
oPrint:StartPage()
//PrintCab()
PrintItem()
//PrintRes()

//oPrint:EndPage()
oPrint:Print()

Return()

Static Function PrintCab()

Local aUnid   := {}
Local aTpDev  := {}
Local cUnid   := {}
Local cTpDev  := {}
Local aMotDev := {}

oPrint:Box(nLinIni, 10, 20, nColFim)
oPrint:Box(nLinIni+10, 10, 40, nColFim)
oPrint:Box(nLinIni+30, 10, 50, nColFim)
oPrint:Box(50, 10, 500, nColFim)
oPrint:Box(500, 10, 550, nColFim)
//oPrint:Box(120, 10, 270, nColFim)
//oPrint:Line(120, 416, 270, 416)

cLogo := ''

If File(cLogo)
	oPrint:SayBitMap(27,720, cLogo,70,70)
EndIf

oPrint:Say(18	,300, "ROMANEIO DE EMBARQUE PARA CARGA - "+ZBQ->ZBQ_NUM+ " SEQUENCIA:"+(cAliasZBQ)->ZBQ_SEQUEN, fTahoma12 )

oPrint:Say(18,12, "Impresso em "+Dtoc(Date())+'-'+SubStr(Time(),1,5)+' - '+cUserName,fTahomaB7)
oPrint:Say(18,770, "Página: "+AllTrim(Str(oPrint:npageCount)))

oPrint:Say(27,15 , 'Embarque' ,fTahoma7)
oPrint:Say(37,15 , ZBQ->ZBQ_NUM, fTahomaB)
oPrint:Line(20,55,40,55)

oPrint:Say(27,57 , 'Sequencia' ,fTahoma7)
oPrint:Say(37,57 ,(cAliasZBQ)->ZBQ_SEQUEN, fTahomaB)
oPrint:Line(20,95,40,95)

oPrint:Say(27,97 , 'Data' ,fTahoma7)
oPrint:Say(37,97 , Dtoc(ZBQ->ZBQ_DTGER), fTahomaB)
oPrint:Line(20,140,40,140)

oPrint:Say(27,141 , 'Responsável' ,fTahoma7)
oPrint:Say(37,141 , ZBQ->ZBQ_USUGER, fTahomaB)
oPrint:Line(20,215,40,215)

//-----------------------------------------
//oPrint:Box(290,10,nLimite,nColFim)
oPrint:Say(47,12, "Pedido" , fTahomaB)
oPrint:Line(40,51,50,51)

oPrint:Say(47,52, "Nota" )
oPrint:Line(40,101,50,101)

oPrint:Say(47,102, "Volumes" )
oPrint:Line(40,141,50,141)
oPrint:Say(47,142, "Cubagem" )
oPrint:Line(40,180,50,180)

oPrint:Say(47,182, "Peso" )
oPrint:Line(40,220,50,220)

oPrint:Say(47,222, "Cliente" )
oPrint:Line(40,599,50,599)
oPrint:Say(47,600, "Transportadora" )
oPrint:Line(40,449,50,449)
oPrint:Say(47,450, "Uf/Municipio" )

Return()

Static Function PrintItem()

    nLCrg := 60
    
    dbSelectArea(cAliasZBQ)
    (cAliasZBQ)->(dbGoTop())
    While !(cAliasZBQ)->(Eof())

        If lFirst 
            PrintCab()
            lFirst := .F.
        EndIf

        nPedidos++
        nVolume += (cAliasZBQ)->C5_VOLUME1
        nCub    += (cAliasZBQ)->C5_ZZCUBA
        nPeso   += (cAliasZBQ)->C5_PBRUTO
        cNumSeq := (cAliasZBQ)->ZBQ_SEQUEN

        oPrint:Say(nLCrg,10, (cAliasZBQ)->ZBQ_PEDIDO)
        oPrint:Say(nLCrg,55, (cAliasZBQ)->C5_NOTA)
        oPrint:Say(nLcrg,100, Transfor((cAliasZBQ)->C5_VOLUME1,'@E 999,999'))
        oPrint:Say(nLcrg,135, Transfor((cAliasZBQ)->C5_ZZCUBA,'@E 9,999.99'))
        oPrint:Say(nLcrg,180, Transfor((cAliasZBQ)->C5_PBRUTO,'@E 99,999.9'))
        oPrint:Say(nlCrg,220, Trim((cAliasZBQ)->NOMECLI))
        oPrint:Say(nLCrg,450, (cAliasZBQ)->C5_XCIDADE)
        If !Empty((cAliasZBQ)->REDESP)
             oPrint:Say(nLCrg,600,(cAliasZBQ)->REDESP)
        Else
             oPrint:Say(nLCrg,600, (cAliasZBQ)->TRANSP)
        EndIf
        
        nLcrg+=10
        If !Empty((cAliasZBQ)->C5_ZZOBEXP)
            oPrint:Say(nLcrg-3,12,'Mensagem Expedicao: '+AllTrim((cAliasZBQ)->C5_ZZOBEXP))
            nLcrg+=7
        EndIf
        oPrint:Line(nLcrg-8,10,nLcrg-8,nColFim)
        
        (cAliasZBQ)->(dbSkip())

        If (cAliasZBQ)->ZBQ_SEQUEN != cNumSeq .And. !(cAliasZBQ)->(Eof())

            PrintRes()
            oPrint:EndPage()
            oPrint:StartPage()
            PrintCab()
            nLCrg := 60

        Endif

    EndDo
    PrintRes()
    oPrint:EndPage()

Return()

Static Function PrintRes()
    oPrint:Say(510,10, 'T o t a i s')
    oPrint:Say(515,10, 'Pedidos')
    oPrint:Say(515,100, 'Volumes')
    oPrint:Say(515,135, 'Cubagem')
    oPrint:Say(515,180, 'Peso')

    oPrint:Say(525,10,Transform(nPedidos, '@E 999' ))
    oPrint:Say(525,100,Transform(nVolume, '@E 999,999' ))
    oPrint:Say(525,135,Transform(nCub, '@E 9,999.99' ))
    oPrint:Say(525,180,Transform(nPeso, '@E 99,999.99' ))
    nPedidos := 0
    nVolume  := 0
    nCub     := 0
    nPeso    := 0

Return()

User Function TstCarga()

MsgRun("Preparando Ambiente","Conexão FTP" , { || RPCSetEnv( '01', '02', ,,,, {}) } )

U_MBRCARGA()

Return()

Static Function FiltSeq()

Local cAlias := GetNextalias()
Local cQuery := "SELECT DISTINCT ZBQ_SEQUEN SEQUENCIA FROM ZBQ010 "
cQuery += "WHERE ZBQ_FILIAL = '  ' AND ZBQ_NUM ='"+ZBQ->ZBQ_NUM+"' AND ZBQ_SEQUEN !='   ' AND D_E_L_E_T_ = ' ' "
dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAlias,.T.,.T.)
While !(cAlias)->(Eof())
        cSeqPad += AllTrim((cAlias)->SEQUENCIA)
        cSeq    += AllTrim((cAlias)->SEQUENCIA)
        aAdd(aSeq,AllTrim((cAlias)->SEQUENCIA))
        lSeq := .T.
    (calias)->(dbSkip())
Enddo

Return()

Static Function SelItens()

Local cQuery := ""

cQuery := "SELECT ZBQ_NUM, ZBQ_SEQUEN, ZBQ_DTGER, ZBQ_HRGER, ZBQ_USUGER, ZBQ_TRANSP, ZBQ_PEDIDO, C5_NOTA,C5_CLIENT, C5_LOJACLI,"
cQuery += " C5_ZZNOMFC,C5_XEST, C5_XCIDADE , C5_VOLUME1, C5_ZZCUBA, C5_PBRUTO, C5_ZZOBEXP, C5_CLIENT+'/'+ C5_LOJACLI+'-'+ C5_ZZNOMFC NOMECLI,  "
cQuery += " ISNULL((SELECT A4_COD+'-'+TRIM(A4_NOME) FROM SA4010 WHERE A4_FILIAL = '  ' AND A4_COD = C5_TRANSP AND SA4010.D_E_L_E_T_ =' ' ),' ') TRANSP, "
cQuery += " ISNULL((SELECT A4_COD+'-'+TRIM(A4_NOME) FROM SA4010 WHERE A4_FILIAL = '  ' AND A4_COD = C5_REDESP AND SA4010.D_E_L_E_T_ =' ' ),' ') REDESP "
cQuery += " FROM ZBQ010 ZBQ, SC5010 SC5 "
cQuery += " WHERE ZBQ_FILIAL= '  ' AND ZBQ_NUM = '"+ZBQ->ZBQ_NUM+"' "
cQuery += " AND ZBQ_SEQUEN IN"+FormatIn(cFiltSeq,'/')
cQuery += " AND C5_FILIAL ='01' AND C5_NUM = ZBQ_PEDIDO " 
cQuery += " AND ZBQ_SEQUEN != '   ' "
cQuery += " AND SC5.D_E_L_E_T_ =' ' AND ZBQ.D_E_L_E_T_ = ' ' "
cQuery += " ORDER BY ZBQ_SEQUEN, C5_XEST, C5_XCIDADE "
dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAliasZBQ,.T.,.T.)

Return()

