#Include "totvs.CH"
#include "topconn.ch"
//#include "tbiconn.ch"


User function MBImpPed()
Local lJob
Local cQry      := ''
Local cAlias    := GetNextAlias()
Local cAliasIt  := GetNextAlias()
Local aCab      := {}
Local aLinha    := {}
Local aItens    := {}
Local cItem     := ''

Local cxFilDA0  := xFilial('DA0')
Local cxFilSA1  := xFilial('SA1')
Local cxFilSA3  := xFilial('SA3')
Local cxFilSC5  := xFilial('SC5')
Local cxFilSC6  := xFilial('SC6')

Local cxFilSE4  := xFilial('SE4')

Local cNum      := ''   //Space( TamSX3("C5_NUM")[1])
Local cFRETMB   := ''
Local cTPFRETE  := ''
Local cCLIENT   := ''
Local cLOJACLI  := ''
Local cTRANSP   := ''
Local cTABELA   := ''
Local cVEND1    := ''
Local dEMISSAO  := CtoD('')
Local cCONDPAG  := ''
Local cMENNOTA  := ''
Local cZZOBPED  := ''
Local nZBASCOM  := 0
Local nZPCOMIS  := 0
Local nZVALCOM  := 0
Local cXOBSINT  := ''
Local dXDTFATU  := CtoD('')
Local dXDTENTR  := CtoD('')
Local aVar2     := {}
Local nXPRZMED  := 0
Local cXVENCTO  := ''
Local cZZTPOPE  := ''
Local nXPERJUR  := 0

// Variáveis utilizadas no item do pedido
Local nValor    := 0
Local nXVLDESC  := 0
Local nXPERDES  := 0
Local nBaseCom  := 0

local aArea     := GetArea()
Local aAreaDA0  := GetArea("DA0")
Local aAreaSA1  := GetArea("SA1")
Local aAreaSA3  := GetArea("SA3")
Local aAreaSE4  := GetArea("SE4")

Local nTamPed   := Tamsx3("C5_XPEDEMP")[1]

If IsBlind()
    lJob    := .t.
Else
    lJob    := .f.
EndIF

// Importa campos padrão do sistema e obrigatórios
// Os campos personalizados do cabeçalho e dos itens, serão tratados no PE M410STTS
// Os possíveis erros da rotina automática serão gravados em tabela personalizada ZZF para
// consulta via BI

// abre loop a partir dos pedidos vindos do ftp

cQry    := "SELECT * FROM vGUA_PEDIDOS_PARA_IMPORTAR"

TcQuery cQry Alias (cAlias) New

Begin Transaction

Do While ! (cQuery)->(Eof())

    // Posiciona tabelas acessórias

    SA1->( DbSetOrder(1))
    SA1->( DbSeek( cxFilSA1 + cCLIENT + cLOJACLI))

    SA3->( DbSetOrder(1))
    SA3->( DbSeek( cxFilSA3 + cVEND1))

	DA0->( dbSetOrder(1))
	DA0->( dbSeek( cxFilDA0 + cTABELA))

	SE4->( dbSetOrder(1))
	SE4->( dbSeek( cxFilSE4 + cCONDPAG))

    // le cabeçalho

    cNumPed     := GetSXENum("SC5","C5_NUM")

    cFRETMB     := IF( ALLTRIM( (cAlias)->HPC_DESCRICAOFRETE) == "C",'2',;
                    IF( ALLTRIM( (cAlias)->HPC_DESCRICAOFRETE) == "F", '4',;
                        IF( ALLTRIM( (cAlias)->HPC_DESCRICAOFRETE) == "S", '3', '1')))

    cTPFRETE    := If( cFRETMB == '2', 'C', 'F')
    cCLIENT     := Left( (cAlias)->CODCLI, 6)
    cLOJACLI    := SubStr( (cAlias)->CODCLI, 7, 2)
    cTRANSP     := (cAlias)->HPC_TRANSPORTADORA
    cTABELA     := (cAlias)->HPC_TABELAPRECO
    cVEND1      := StrZero( (cAlias)->HPC_REPRESENTANTE, 3)
    dEMISSAO	:= CTOD( (cAlias)->HPC_DTPEDIDO)
    cMENNOTA    := If( ! Empty( (cAlias)->HPC_ORDEMCOMRA), 'ORDEM CLIENTE ' + (cAlias)->HPC_ORDEMCOMRA, '')
    cXPEDEMP    := Padr( (cAlias)->HPC_NUMPEDIDOEMP, nTamPed)
    cZZOBPED    := (cAlias)->HPC_OBSERVACAOFAT
    nZBASCOM    := (cAlias)->HPC_VALORBASECOMISSAO
    nZPCOMIS    := (cAlias)->HPC_PERCENTUALCOMISSAO
    nZVALCOM    := (cAlias)->HPC_VALORCOMISSAO
    cXOBSINT    := Trim( (cAlias)->OBSINT)
    dXDTFATU    := CtoD( substr( (cAlias)->XDTFAT, 9, 2) + '/' + substr( (cAlias)->XDTFAT, 6, 2) + '/' + Left( (cAlias)->XDTFAT,4))
    dXDTENTR    := Ctod( (cAlias)->XDTENT)
    aVar2       := MediaP()
    nXPRZMED    := aVar2[1,1]
    cXVENCTO    := aVar2[1,2]
    cZZTPOPE    := TipoOper()
    nXPERJUR    := PerJur()

    cCONDPAG	:= CondPag( cXVENCTO)

    // Carrega array para rotina automática

    aAdd( aCab, { 'C5_FILIAL',      cxFilSC5,           null})
    aAdd( aCab, { 'C5_NUM',         cNum,               null})
    aAdd( aCab, { 'C5_TIPO',        'N',                NULL})
    aAdd( aCab, { 'C5_TPFRETE',     cTPFRETE,           null})
    aAdd( aCab, { 'C5_FRETEMB',     cFRETMB,            null})
    aAdd( aCab, { 'C5_CLIENT',      cCLIENT,            null})
    aAdd( aCab, { 'C5_CLIENTE',     cCLIENT,            null})
	aAdd( aCab, { 'C5_LOJACLI',     cLOJACLI,           null})
	aAdd( aCab, { 'C5_LOJAENT',     cLOJACLI,           null})
	aAdd( aCab, { 'C5_TRANSP',      cTRANSP,            null})
    aAdd( aCab, { 'C5_REDESP',      cTRANSP,            null})
    aAdd( aCab, { 'C5_TABELA',      cTABELA,            null})
    aAdd( aCab, { 'C5_VEND1',       cVEND1,             null})
    aAdd( aCab, { 'C5_VEND2',       SA3->A3_SUPER,      null})
    aAdd( aCab, { 'C5_VEND3',       SA3->A3_GEREN,      null})
    aAdd( aCab, { 'C5_VEND4',       "001",              null})
    aAdd( aCab, { 'C5_EMISSAO',     dEMISSAO,           null})
    aAdd( aCab, { 'C5_CONDPAG',     cCONDPAG,           null})
	aAdd( aCab, { 'C5_MENNOTA',     cMENNOTA,           null})
    aAdd( aCab, { 'C5_XPEDEMP',     cXPEDEMP,           null})
    aAdd( aCab, { 'C5_ZZOBPED',     cZZOBPED,           null})
    aAdd( aCAb, { 'C5_MOEDA',       1,                  null})
    aAdd( aCab, { 'C5_ZZMGDES',     '1',                null})
    aAdd( aCab, { 'C5_TIPOCLI',     SA1->A1_TIPO,       null})
    aAdd( aCab, { 'C5_XHRIMP',      Time(),             null})
    aAdd( aCab, { 'C5_XTPCOMI',     DA0->DA0_XTPCOM,    null})
    aAdd( aCab, { 'C5_ZBASCOM',     nBASCOM,            null})
    aAdd( aCab, { 'C5_ZPCOMIS',     nZPCOMIS,           null})
    aAdd( aCab, { 'C5_ZVALCOM',     nZVALCOM,           null})
    aAdd( aCab, { 'C5_XOBSINT',     cXOBSINT,           null})
    aAdd( aCab, { 'C5_XDTFATU',     dXDTFATU,           null})
    aAdd( aCab, { 'C5_XDTENTR',     dXDTENTR,           null})
    aAdd( aCab, { 'C5_XPRZMED',     nXPRZMED,           null})
    aAdd( aCab, { 'C5_XVENCTO',     cXVENCTO,           null})
    aAdd( aCab, { 'C5_ZCALFRT',     'S',                null})
    aAdd( aCab, { 'C5_SLENVT',      '2',                null})
    aAdd( aCab, { 'C5_RET20G',      'N',                null})
    aAdd( aCab, { 'C5_ZFRECOM',     'S',                null})
    aAdd( aCab, { 'C5_BANCO',       '001',              null})
    aAdd( aCab, { 'C5_ZZTPOPE',     cZZTPOPE,           null})
    aAdd( aCab, { 'C5_ZZNOMFC',     SA1->A1_NOME,       null})
    aAdd( aCab, { 'C5_ZZDTENT',     Date(),             null})
    aAdd( aCab, { 'C5_ZZTPBOL',     SA1->A1_ZZTPBOL,    null})
    aAdd( aCab, { 'C5_XPERJUR',     nXPERJUR,           null})
	aAdd( aCab, { 'C5_ZCALSUF',     SA1->A1_CALCSUF,    null})
	aAdd( aCab, { 'C5_ZZOBCAD',     If( SA1->A1_MSBLQL == '1','Cliente Bloqueado',''),  null})
    aAdd( aCab, { 'C5_ZZTPBOL',     SA1->A1_ZZTPBOL,    null})
    aAdd( aCab, { 'C5_XCOMCLI',     SA1->A1_COMIS,      null})
    aAdd( aCab, { 'C5_ZZNOMFC',     SA1->A1_NOME,       null})
    aAdd( aCab, { 'C5_XCIDADE',     ALLTRIM(SA1->A1_MUN) + ' - ' + SA1->A1_EST,         null})
    aAdd( aCab, { 'C5_XEST',        SA1->A1_EST,        null})
    aAdd( aCab, { 'C5_XCOMRPD',     SA3->A3_ZZPMIN,     null})
    aAdd( aCab, { 'C5_XCOMRPA',     SA3->A3_ZZPMAX,     null})

    // le itens

    cQry    := "SELECT * FROM vGUA_PEDITENS_PARA_IMPORTAR WHERE PedEmp = '" + cXPEDEMP + "' ORDER BY numSequen"

    TcQuery cQry Alias (cAliasIt) New

    cItem   := '01'

    Do While ! (cAliasIt)->( Eof())

        nValor  := (cAliasIt)->vlrVenda * (cAliasIt)->qtdeVend
        nZZCUBA := round( U_MBCALCUB( (cAliasIt)->codProd, (cAliasIt)->qtdeVend, .T.), 2)
        nXVLDESC    := (cAliasIt)->vlrDesc * (cAliasIt)->qtdeVend

        Do Case
            Case (cAliasIt)->desconto >= 100
				nXPERDES := 99
			Case (cAliasIt)->desconto <=-100
				nXPERDES := -99
		OTHERWISE
                nXPERDES := (cAliasIt)->desconto
        ENDCASE
   
        nBaseCom    := ROUND( (cAliasIt)->vlrVenda * (cAliasIt)->qtdeVend, 2)

        aLinha  :=  {}

        aAdd( aLinha, { 'C6_FILIAL',        cxFilSC6,               null})
		aAdd( aLinha, { 'C6_NUM',           cNumPed,                null})
        aAdd( aLinha, { 'C6_ITEM',          cItem,                  null})
        aAdd( aLinha, { 'C6_PRODUTO',       (cAliasIt)->codProd,    null})
        aAdd( aLinha, { 'C6_XITEORI',       (cAliasIt)->codProd,    null})
        aAdd( aLinha, { 'C6_XPEDEMP',       cXPEDEMP,               null})
        aAdd( aLinha, { 'C6_DESCRI',        (cAliasIt)->Descr,      null})
        //aAdd( aLinha, { 'C6_PRUNIT',        (cAliasIt)->tabValor,   null})        // no fonte IMPPEDMB há duas linhas gravando o preço unitário
        aAdd( aLinha, { 'C6_QTDVEN',        (cAliasIt)->qtdeVend,   null})
        aAdd( aLinha, { 'C6_XQTDORI',       (cAliasIt)->qtdeVend,   null})
        aAdd( aLinha, { 'C6_PRCVEN',        (cAliasIt)->vlrVenda,   null})
        aAdd( aLinha, { 'C6_ZPRCUNI',       (cAliasIt)->vlrVenda,   null})
        aAdd( aLinha, { 'C6_PRUNIT',        (cAliasIt)->vlrVenda,   null})
        aAdd( aLinha, { 'C6_VALOR',         nValor,                 null})
        aAdd( aLinha, { 'C6_ZTABELA',       (cAliasIt)->tabItens,   null})
        aAdd( aLinha, { 'C6_LOCAL',         '10',                   null})
        aAdd( aLinha, { 'C6_CLI',           cCLIENT,                null})
        aAdd( aLinha, { 'C6_LOJA',          cLOJACLI,               null})
        aAdd( aLinha, { 'C6_UM',            (cAliasIt)->UM,         null})
        aAdd( aLinha, { 'C6_SEGUM',         (cAliasIt)->UM2,        null})
        aAdd( aLinha, { 'C6_ZZTPOPE',       cZZTPOPE,               null})
        aAdd( aLinha, { 'C6_ZZCUBA',        nZZCUBA,                null})
        aAdd( aLinha, { 'C6_XPRCTAB',       (cAliasIt)->Preco,      null})
        aAdd( aLinha, { 'C6_ZPRTAB',        (cAliasIt)->Preco,      null})
        aAdd( aLinha, { 'C6_XVLDESC',       nXVLDESC,               null})
        aAdd( aLinha, { 'C6_XPERDES',       nXPERDES,               null})
        aAdd( aLinha, { 'C6_ZBASCOM',       nBaseCom,               null})
        //aAdd( aLinha, { 'C6_MSBLQL',        '2',                    null})
        //aAdd( aLinha, { 'C6_RATEIO',        '2',                    null})
        aAdd( aLinha, { 'C6_TPOP',          'F',                    null})
        aAdd( aLinha, { 'C6_INTROT',        '1',                    null})




        aadd( aItens,aLinha)

        (cAliasIt)->( DbSkip())

    EndDo

    (cAliasIt)->( DbCloseArea())

    // executa rotina automatica

    // tratativas pós rotina automática

    (cAlias)->( DbSkip())

ENDDO

(cAlias)->( DbCloseArea())

End Transaction

RestArea( aAreaDA0)
RestArea( aAreaSA1)
RestArea( aAreaSA3)
RestArea( aAreaSE4)
RestArea( aArea)

RETURN




Static function MediaP()
Local   aPrazoOri := {}
Local   aPrazo    := {}
Local   nDias     := 0
Local   nMediaP   := 0
Local   cPrazoM   := ''
Local   p           := 0

//Analise Prazo Negociado....-----------------------------
If ! Empty( AllTrim( (cAlias)->PRAZO))
    aPrazoOri := StrTokarr2( (cAlias)->PRAZO,'/')
EndIf

If Len(aPrazoOri) > 0
    For p := 1 To Len(aPrazoOri)
        If Val(aPrazoOri[p]) > 0
            aAdd(aPrazo,Val(aPrazoOri[p]))
            nDias += Val(aPrazoOri[p])
        EndIf
    Next p
    nMediaP := nDias/Len(aPrazo)
    For p:= 1 To Len(aPrazo)
        cPrazoM += Alltrim(Str(aprazo[p]))+'/'
    Next P
EndIf

Return {nMediaP, cPrazoM}



Static Function TipoOper()
Local cCodPed   := (cAlias)->HPC_CODIGOTIPOPEDIDO
Local cRet      := ''

Do CASE

    Case cCodPed == 'C'
        cRet := '12'

    Case cCodPed == 'B'
        cRet := '04'

    Case cCodPed == 'E'
        cRet := '09'

    Case cCodPed == 'N'
        cRet := '01'

OTHERWISE

    cRet := '99'

EndCase

Return cRet



Static Function PerJur()
Local nRet  := 0

If SA1->A1_DTCAD > stod('20181231') .And. SA1->A1_XCOBJUR <> 'N' .AND. Empty(SA1->A1_GRPVEN)

    If SE4->E4_XPRZMED >= 60
        nRet := 1.5
    ElseIf SE4->E4_XPRZMED >= 90 
        nRet := 3
    EndIf
EndIf

Return nRet



Static Function x( cVenc)
Local cCondPg   := AllTrim( (cAlias)->CONDPG)
Local cFormPg   := (cAlias)->HPC_FORMAPAGAMENTO
Local cRet      := ''
Local cXCond    := ''

If AllTrim( cFormPg) != 'PA'

    If Empty( cVenc) .And. SubStr( cCondPg, 3, 1) $ "F/M"
        cRet := "001"
    ElseIf ! Empty( cVenc)
        cXCond := BuscaCond(AllTrim( cVenc))
        If !Empty(cXCond)
            SC5->C5_CONDPAG := cXCond
        EndIf
    EndIf

//Caso pedido seja ANTECIPADO, força entrada no pgto a vista
Else
    cRet    := '001'
EndIf

Return cRet



Static Function BuscaCond(cCond)

//Local cquery     := ""
//Local cAlias     := GetNextAlias()
Local cCondPesq  := Replace(SubStr(cCond,1,Len(cCond)-1),"/",",")
Local cRet       := ''
Local aAreaSE4   := GetArea( 'SE4')

SE4->( DbSeek( xFilial('SE4') + cCondPesq))

//cQuery := "SELECT * FROM SE4010 WHERE E4_FILIAL = '01' AND E4_COND ='"+cCondPesq+"' AND D_E_L_E_T_ = ' ' AND E4_XTPCOND <> 'F' "
//dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAlias,.T.,.T.)

If ! SE4->(Eof()) .and. SE4->E4_XTPCOND <> 'F'
	cRet := SE4->E4_CODIGO
EndIf

//(cAlias)->(dbCloseArea())

RestArea( aAreaSE4)

Return cRet



User Function Manga( nPts, cVend)
Local aAreaSA3  := GetArea("SA3")

If cVend = '133'

    SA3->( DbSetOrder(1))

    If SA3->( DbSeek( FwFilial("SA3") + cVend))

        nPts    =- SA3->A3_ZZMANGA

    EndIf

    RestArea( aAreaSA3)

EndIf

Return nPts



User function LibPV( cFilLib, cNumLib)

Local aArea     := GetArea()
Local aAreaSC5  := GetArea("SC5")
Local aAreaSC6  := GetArea("SC6")

Local lRet      := .T.
Local nQtdLib   := 0

SC5->( DBSetOrder(1))
SC5->( DbSeek( cFilLib + cNumLib))

If ! RecLock("SC5", .f.)
    lRet    := .F.
Endif

SC6->( DBSetOrder(1))
SC6->( DBSeek( cFilLib + cNumLib))

While ! SC6->(EOF()) .and. SC6->C6_FILIAL = cFilLib .And. SC6->C6_NUM = cNumLib .and. lRet

    //nValTot += SC6->C6_VALOR
    //nQtdLib := SC6->C6_QTDLIB

    //ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
    //³Recalcula a Quantidade Liberada                                         ³
    //ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
    If RecLock("SC6",.f.) //Forca a atualizacao do Buffer no Top
        //ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
        //³Libera por Item de Pedido                                               ³
        //ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
        //Begin Transaction
        /*
        ±±ÚÄÄÄÄÄÄÄÄÄÄÂÄÄÄÄÄÄÄÄÄÄÂÄÄÄÄÄÄÄÂÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÂÄÄÄÄÄÄÂÄÄÄÄÄÄÄÄÄÄ¿±±
        ±±³Funcao    ³MaLibDoFat³ Autor ³Eduardo Riera          ³ Data ³09.03.99 ³±±
        ±±ÃÄÄÄÄÄÄÄÄÄÄÅÄÄÄÄÄÄÄÄÄÄÁÄÄÄÄÄÄÄÁÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÁÄÄÄÄÄÄÁÄÄÄÄÄÄÄÄÄÄ´±±
        ±±³Descri+.o ³Liberacao dos Itens de Pedido de Venda                      ³±±
        ±±ÃÄÄÄÄÄÄÄÄÄÄÅÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ´±±
        ±±³Retorno   ³ExpN1: Quantidade Liberada                                  ³±±
        ±±ÃÄÄÄÄÄÄÄÄÄÄÅÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ´±±
        ±±³Transacao ³Nao possui controle de Transacao a rotina chamadora deve    ³±±
        ±±³          ³controlar a Transacao e os Locks                            ³±±
        ±±ÃÄÄÄÄÄÄÄÄÄÄÅÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ´±±
        ±±³Parametros³ExpN1: Registro do SC6                                      ³±±
        ±±³          ³ExpN2: Quantidade a Liberar                                 ³±±
        ±±³          ³ExpL3: Bloqueio de Credito                                  ³±±
        ±±³          ³ExpL4: Bloqueio de Estoque                                  ³±±
        ±±³          ³ExpL5: Avaliacao de Credito                                 ³±±
        ±±³          ³ExpL6: Avaliacao de Estoque                                 ³±±
        ±±³          ³ExpL7: Permite Liberacao Parcial                            ³±±
        ±±³          ³ExpL8: Tranfere Locais automaticamente                      ³±±
        ±±³          ³ExpA9: Empenhos ( Caso seja informado nao efetua a gravacao ³±±
        ±±³          ³       apenas avalia ).                                    ³±±
        ±±³          ³ExpbA: CodBlock a ser avaliado na gravacao do SC9           ³±±
        ±±³          ³ExpAB: Array com Empenhos previamente escolhidos            ³±±
        ±±³          ³       (impede selecao dos empenhos pelas rotinas)          ³±±
        ±±³          ³ExpLC: Indica se apenas esta trocando lotes do SC9          ³±±
        ±±³          ³ExpND: Valor a ser adicionado ao limite de credito          ³±±
        ±±³          ³ExpNE: Quantidade a Liberar - segunda UM                    ³±±
        */

        //MaLibDoFat(SC6->(RecNo()),@nQtdLib,.T.,.F.,.T.,.F.,.F.,.F.)
        nQtdLib    := MaLibDoFat( SC6->(RecNo()), SC6->C6_QTDVEN,.T.,.T.,.F.,.F.,.F.,.F.)
        If nQtdLib <> SC6->C6_QTDVEN
            Alert("Não foi possível liberar " + AllTrim( Str( SC6->C6_QTDVEN)) + " do produto " + SC6->C6_PRODUTO)
            lRet    := .f.
        EndIf
        SC6->( MsUnlock())
    Else
        lRet    := .f.
    EndIf

    If lRet
        SC6->( dbSkip())
    Else
        Exit
    EndIf
     
End

//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
//³Atualiza o Flag do Pedido de Venda                                      ³
//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ

If lRet
    lRet    := MaLiberOk({cNumLib},.F.)
EndIf

SC5->( MsUnlock())

RestArea( aAreaSC6)
RestArea( aAreaSC5)
RestArea( aArea)

RETURN lRet



User Function MntCarga( aPedidos, nTipo)
Local lRet      := .T.
Local aCab      := {}   // Array do Cabeçalho da Carga
Local aItem     := {}   // Array dos Pedidos da Carga
Local nX        := 0

Local aArea     := GetArea()
Local aAreaSC5  := GetArea("SC5")
Local aAreaSA1  := GetArea("SA1")

Local cxFilSA1  := FwFilial("SA1")

Default nTipo   := 1

if nTipo = 0
    Return mntcg( aPedidos)
EndIf

Private lMsHelpAuto := .T. //Variavel de controle interno do ExecAuto
Private lMsErroAuto := .F. //Variavel que informa a ocorrência de erros no ExecAuto

aCab := {;   
    {"DAK_FILIAL", xFilial("DAK"),             Nil},;
    {"DAK_COD"   , GETSX8NUM("DAK","DAK_COD"), Nil},; //Campo com inicializador padrão para pegar GESX8NUM
    {"DAK_SEQCAR", "01",                       Nil},;
    {"DAK_ROTEIR", "999999",                   Nil},;
    {"DAK_CAMINH", "",                         Nil},;
    {"DAK_MOTORI", "",                         Nil},;
    {"DAK_PESO"  , 0,                          Nil},; // Calculado pelo OMSA200
    {"DAK_DATA"  , DATE(),                     Nil},;
    {"DAK_HORA"  , TIME(),                     Nil},;
    {"DAK_JUNTOU", "Manual",                   Nil},;
    {"DAK_ACECAR", "2",                        Nil},;
    {"DAK_ACEVAS", "2",                        Nil},;
    {"DAK_ACEFIN", "2",                        Nil},;
    {"DAK_FLGUNI", "2",                        Nil},; //Campo com inicializador padrão  - 2
}

    //{"DAK_TRANSP", cTransp,                    Nil};

SA1->(DbSetOrder(1))
SC5->(DbSetOrder(1))

For nX := 1 to Len( aPedidos)

    SC5->(DbSeek( aPedidos[nx,1] + aPedidos[nx,2]))

    // Posiciona no cliente
    SA1->( DbSeek( cxFilSA1 + SC5->C5_CLIENTE + SC5->C5_LOJACLI))

    // Este array não tem o formato padrão de execuções automáticas
    Aadd(aItem, {;
        aCab[2,2],; // 01 - Código da carga
        "999999" ,; // 02 - Código da Rota - 999999 (Genérica)
        "999999" ,; // 03 - Código da Zona - 999999 (Genérica)
        "999999" ,; // 04-  Código do Setor - 999999 (Genérico)
        SC5->C5_NUM   ,; // 05 - Código do Pedido Venda
        SA1->A1_COD   ,; // 06 - Código do Cliente
        SA1->A1_LOJA  ,; // 07 - Loja do Cliente
        SA1->A1_NOME  ,; // 08 - Nome do Cliente
        SA1->A1_BAIRRO,; // 09 - Bairro do Cliente
        SA1->A1_MUN   ,; // 10 - Município do Cliente
        SA1->A1_EST   ,; // 11 - Estado do Cliente
        SC5->C5_FILIAL,; // 12 - Filial do Pedido Venda
        SA1->A1_FILIAL,; // 13 - Filial do Cliente
        SC5->C5_PESOL ,; // 14 - Peso Total dos Itens
        SC5->C5_ZZCUBA,; // 15 - Volume Total dos Itens
        ''            ,; // 16 - Hora Chegada
        ''            ,; // 17 - Time Service
        Nil           ,; // 18 - Não Usado
        dDatabase     ,; // 19 - Data Chegada
        dDatabase     ,; // 20 - Data Saída
        Nil           ,; // 21 - Não Usado
        Nil           ,; // 22 - Não Usado
        0             ,; // 23 - Valor do Frete
        0             ,; // 24- Frete Autonomo
        0             ,; // 25 - Valor Total dos Itens (Calculado pelo OMSA200)
        0             ,; // 26 - Quantidade Total dos Itens (Calculado pelo OMSA200)
        Nil           ,; // 27 - Não usado
        ''            }) // 28 - Transportadora redespachante (não obrigatório)

Next nX

SetFunName("OMSA200")

MSExecAuto( { |x, y, z| OMSA200(x, y, z) }, aCab, aItem, 3 )

If lMsErroAuto
    Alert("Erro no ExecAuto do OMSA200")
    cMsgErro := MostraErro()
    //DisarmTransaction()
    Alert(cMsgErro)
Else
    Alert("Sucesso na execução do ExecAuto OMSA200")
EndIf

lRet    := ! lMsErroAuto

RestArea( aAreaSA1)
RestArea( aAreaSC5)
RestArea( aArea)

Return lRet




Static Function MntCg( aPedidos)
//Local lRet      := .t.
Local cSeqDAI   := '000000'
Local nX        := 0
Local aArea     := GetArea()
Local aAreaSC5  := GetArea("SC5")
Local aAreaSC9  := GetArea("SC9")
//Local cFilSC9   := xFilial('SC9')
Local cNumDAI   := GetSXENum('DAK','DAK_COD')

ConfirmSx8()

RecLock('DAK',.T.)
Replace DAK->DAK_FILIAL With aPedidos[1][1]
Replace DAK->DAK_COD With cNumDAI
Replace DAK->DAK_SEQCAR With '01'
Replace DAK->DAK_ROTEIR With '999999'
Replace DAK->DAK_PESO With 0 //nPesDAK
Replace DAK->DAK_CAPVOL With 0 //nVolDak
Replace DAK->DAK_PTOENT With 1
Replace DAK->DAK_VALOR With 0 //nValDAK
Replace DAK->DAK_DATA With Date()
Replace DAK->DAK_HORA With Time()
Replace DAK->DAK_JUNTOU With "MANUAL"
Replace DAK->DAK_ACECAR With "2"
Replace DAK->DAK_ACEVAS With "2"
Replace DAK->DAK_ACEFIN With "2"
Replace DAK->DAK_FLGUNI With "2"
Replace DAK->DAK_CDTPOP With "1"

SC5->( DbSetOrder(1))
SC9->( DbSetOrder(1))

For nX := 1 to Len( aPedidos)

    SC5->( DbSeek( aPedidos[nx][1] + aPedidos[nx][2]))
    cSeqDAI := Soma1(cSeqDAI)

    RecLock('DAI',.T.)
    Replace DAI->DAI_FILIAL With xFilial('DAI')
    Replace DAI->DAI_COD With cNumDAI
    Replace DAI->DAI_SEQCAR With '01'
    Replace DAI->DAI_SEQUEN With cSeqDAI
    Replace DAI->DAI_PEDIDO With aPedidos[nx][2]
    Replace DAI->DAI_CLIENT With SC5->C5_CLIENT
    Replace DAI->DAI_LOJA With SC5->C5_LOJACLI
    Replace DAI->DAI_PESO With SC5->C5_PESOL
    Replace DAI->DAI_CAPVOL With SC5->C5_ZZCUBA
    Replace DAI->DAI_PERCUR With "999999"
    Replace DAI->DAI_ROTA With "999999"
    Replace DAI->DAI_ROTEIR With "999999"
    Replace DAI->DAI_DATA With Date()
    Replace DAI->DAI_HORA With Time()
    Replace DAI->DAI_CARORI With "CARGA"
    MsUnlock('DAI')
    //nPesDAK += DAI->DAI_PESO
    DAK->DAK_PESO += DAI->DAI_PESO

    //nVolDak += DAI->DAI_CAPVOL
    DAK->DAK_CAPVOL += DAI->DAI_CAPVOL

    //nValDAK += SC5->C5_ZTOTPED
    DAK->DAK_VALOR += SC5->C5_ZTOTPED

    If SC9->( dbSeek( aPedidos[nX][1] + aPedidos[nX][2]))
        While !SC9->(Eof()) .And. SC9->C9_FILIAL = aPedidos[nX][1] .and. SC9->C9_PEDIDO == aPedidos[nX][2]
            RecLock('SC9',.F.)
/*            If !Empty(SC9->C9_BLEST)
                Replace SC9->C9_BLEST With ' '
                Replace SC9->C9_DATALIB With Date()
            EndIf
*/          Replace SC9->C9_CARGA With cNumDAI
            Replace SC9->C9_SEQCAR With '01'
            Replace SC9->C9_SEQENT With cSeqDAI
            //Replace SC9->C9_BLCRED With ' '
            MsUnlock('SC9')
            SC9->(dbSkip())
        Enddo
    EndIf

    RecLock('SC5',.F.)
    Replace SC5->C5_ZCARGA With cNumDAI
    Replace SC5->C5_XSTSOBS With 'Recebido em Apto a Faturar'
    Msunlock('SC5')

Next nX

DAK->( MsUnlock())

RestArea( aAreaSC9)
RestArea( aAreaSC5)
RestArea( aArea)

Return cNumDAI
