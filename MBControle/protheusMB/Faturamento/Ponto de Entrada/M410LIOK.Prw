#Include "Protheus.ch"

User Function M410LIOK()

	Local lRet := .T.

	If n == 1

		//Validando o Armazem para operações diferentes de venda...
    /*If M->C5_ZZTPOPE != "01" 
        If Val(M->C5_XLOCAL)<11
            MsgInfo('Necessário informar um armazem válido (diferente de 10 ) para operação diferente de venda.')
            Return(.F.)    
        EndIf
    EndIf*/
    
    //Validando o tipo de bonificação...
    If M->C5_ZZTPOPE =="04" .and. Empty(M->C5_XTPBONI) 
        MsgInfo('Necessário informar o <b>tipo de bonificação</b> para pedidos de <b>bonificação</b>.')
        Return(.F.)
    EndIf

EndIf

If M->C5_TIPO == "N"
    Processa( {|| U_xCalcLbMc() }, "Aguarde...", "Analisando Itens do Pedido",.F.)
EndIf

Return(lRet)

User Function xCalcLbMc(lTudo)

Local nAliqPIs    := GetNewPar( 'MV_TXPIS' ,0)
Local nAliqCof    := GetNewPar( 'MV_TXCOFIN' ,0)
Local aEstadosIcm :={'AC', 0.07, 'AL', 0.07, 'AM', 0.07, 'AP', 0.07, 'BA', 0.07, 'CE', 0.07, 'DF', 0.07, 'ES', 0.07, 'EX', 0.07, 'GO', 0.07, 'MA', 0.07, 'MG', 0.12, 'MS', 0.07, 'MT', 0.07, 'PA', 0.07, 'PB', 0.07, 'PE', 0.07, 'PI', 0.07, 'PR', 0.12, 'RJ', 0.12, 'RN', 0.07, 'RO', 0.07, 'RR', 0.07, 'RS', 0.12, 'SC', 0.12, 'SE', 0.07, 'SP', 0.18, 'TO', 0.07}
Local nContra     := 0
Local nDespFx     := GetNewPar( 'MV_NDESPFX' ,0.15)
Local nMgErro     := GetNewPar( 'MV_NMGERRO' ,0.01)
Local nManga      := GetNewPar( 'MV_NMANGA' ,0)

Local nPComG   := GetNewPar( 'MV_NCOMGMG',0.06)
Local nPcomD   := GetNewPar( 'MV_NCOMDMG',0.06)
Local nPBdgMkt := GetNewPar( 'MV_NMARKET',0.02)
Local nPBdgAdm := GetNewPar( 'MV_NADMMG' ,0)
Local nPBdgCml := GetNewPar( 'MV_NCMLMG' ,0)
Local nPBdgIND := GetNewPar( 'MV_NINDMG' ,0)
Local nPBdgTrp := GetNewPar( 'MV_NTRPMG ',0)
Local nPBdgGEG := GetNewPar( 'MV_NGEGMG' ,0)

Local nValcom := 0
Local nValPis := 0
Local nPFrete := 0

Default lTudo := .F.

Private cCodMun
Private cCodEstado

ProcRegua(0)

dbSelectArea('SA1')
dbSetOrder(1)
dbSeek(xFilial('SA1') + M->C5_CLIENTE + M->C5_LOJACLI)

//Avaliação de percentual de contrato...
dbSelectArea('SA1')
dbSetOrder(1)
If dbSeek(xFilial('SA1')+M->C5_CLIENT+M->C5_LOJACLI)
    //Valida Verbas cadastradas na AOB
    dbSelectArea('AOB')
    dbSetOrder(2)
    If dbSeek(xFilial('AOB')+'SA1'+SA1->A1_FILIAL+M->C5_CLIENTE + M->C5_LOJACLI)
        While !AOB->(Eof()) .And. AllTrim(AOB->AOB_ENTIDA+AOB->AOB_CHAVE) =="SA1"+SA1->A1_FILIAL+M->C5_CLIENTE + M->C5_LOJACLI
            If AOB->AOB_XVIGEN >= Date()
                nContra += AOB->AOB_XPERCE
            EndIf
            AOB->(dbSkip())
        EndDo
    EndIf
If M->C5_FRETEMB == '2'
    nxFrete := Tabela("ZY",SA1->A1_EST,.f.)
    nPFrete := Val(nxFrete)
ElseIf M->C5_FRETEMB $ '1/3' //CIF Redespacho ou Fob Redespacho
    nPFrete := 5
EndIf

EndIf
If MV_PAR08 == 1 .Or. ltudo
    M->C5_XVMGERR    := 0
    M->C5_XVMANGA    := 0
    M->C5_XVDESPF    := 0
    M->C5_XVCOMD     := 0
    M->C5_XVCOMG     := 0
    M->C5_XVIRPJC    := 0
    M->C5_XVCOF      := 0
    M->C5_XVPIS      := 0
    M->C5_XVICMS     := 0
    M->C5_XPICMS     := 0
    M->C5_XVCUSTO    := 0
    M->C5_XVFRETE    := 0
    M->C5_ZTOTPED    := 0
    M->C5_XVCOMIS    := 0
    M->C5_XVMARKE    := 0
    M->C5_XPFRETE    := 0
    M->C5_XVFRETE    := 0

    //Tratamento Campos antigos
    M->C5_ZTOTPED	:= 0
    M->C5_XVLRBRU	:= 0
    M->C5_XCUSTO	:= 0
    M->C5_XFRETE	:= 0
    M->C5_XDESPFX	:= 0
    M->C5_XICMS		:= 0
    M->C5_XPIS		:= 0
    M->C5_XCOFINS	:= 0
    M->C5_XIRCSLL	:= 0
    M->C5_XMGERRO	:= 0
    M->C5_XMARKET	:= 0
    M->C5_XVERBA	:= 0
    M->C5_XMANGA	:= 0
    M->C5_XBASCOM	:= 0
    M->C5_XVLCOMI	:= 0
    M->C5_XVLCOMG	:= 0
    M->C5_XVLCOMD	:= 0
EndIf
//Trata como será feito o laço para recalculo
If MV_PAR08 == 1 .Or. lTudo
    nLinIni := 1
    nLinFim := Len(Acols)
else
    nLinIni := n
    nLinFim := n
EndIF

//For nLin := 1 To Len(aCols)
nLin := 1
For nLin := nLinIni To nLinFim

    dbSelectArea('SB1')
    dbSetOrder(1)
    dbSeek(xFilial('SB1') + aCols[nLin,GDFieldPos("C6_PRODUTO")])
    
    IncProc('Avaliando Item '+AllTrim(SB1->B1_COD)+' '+SB1->B1_DESC)

    If !acols[nLin][Len(aHeader)+1]

        nVenda := aCols[nLin,GDFieldPos("C6_PRCVEN")]
        nPosIcm := aScan(aEstadosICM,{|x| Transform(x, '@E' ) == SA1->A1_EST})
        nIcm    := aEstadosIcm[nPosIcm + 1]*100

        aCols[nLin,GDFieldPos("C6_XCUSTO")] :=	SB1->B1_ZZVLIND

        aCols[nLin,GDFieldPos("C6_XPFRETE")] := nPFrete
        aCols[nLin,GDFieldPos("C6_XVFRETE")] := nVenda*(nPFrete/100)

        aCols[nLin,GDFieldPos("C6_XPCOMIS")] := aCols[nLin,GDFieldPos("C6_COMIS1")]
        aCols[nLin,GDFieldPos("C6_XVCOMIS")] := nVenda*(aCols[nLin,GDFieldPos("C6_COMIS1")]/100)
        aCols[nLin,GDFieldPos("C6_XVCOMD")]  := nVenda*(nPComD/100)
        aCols[nLin,GDFieldPos("C6_XVCOMG")]  := nVenda*(nPComG/100)

        aCols[nLin,GDFieldPos("C6_XPICMS ")] := nIcm
        aCols[nLin,GDFieldPos("C6_XVICMS ")] := aCols[nLin,GDFieldPos("C6_PRCVEN")]*(nIcm/100)

        aCols[nLin,GDFieldPos("C6_XVPIS")]   := (nVenda * (1-(nIcm/100)) )*(nAliqPIs/100)
        aCols[nLin,GDFieldPos("C6_XVCOF")]   := (nVenda * (1-(nIcm/100)) )*(nAliqCof/100)
        aCols[nLin,GDFieldPos("C6_XVIRPJC")] := (nVenda * (1-(nIcm/100)) )*0.0308

        aCols[nLin,GDFieldPos("C6_XVCONTR")] := nVenda*(nContra/100)

        aCols[nLin,GDFieldPos("C6_XVMKT")]     := nVenda * (nPBdgMkt/100)
        aCols[nLin,GDFieldPos("C6_XVDESPF")]   := nVenda * (nDespFx/100)
        aCols[nLin,GDFieldPos("C6_XVMGERR")]   := nVenda * 0.01
        aCols[nLin,GDFieldPos("C6_XVMANGA")]   := nVenda * 0

        aCols[nLin,GDFieldPos("C6_XVALMO")]  := nVenda * (nDespFx/100)
        aCols[nLin,GDFieldPos("C6_XVALGEG")] := nVenda *(nPBdgGEG/100)
        aCols[nLin,GDFieldPos("C6_XVALTRA")] := nVenda * (nPBdgTrp/100)
        aCols[nLin,GDFieldPos("C6_XVALIND")] := nVenda * (nPBdgIND/100)
        aCols[nLin,GDFieldPos("C6_XVALCML")] := nVenda * (nPBdgCml/100)
        aCols[nLin,GDFieldPos("C6_XVADM")]   := nVenda * (nPBdgAdm/100)
        

        nValMc := aCols[nLin,GDFieldPos("C6_PRCVEN")] - ;
                    aCols[nLin,GDFieldPos("C6_XCUSTO")] - ;
                    aCols[nLin,GDFieldPos("C6_XVPIS")]  - ;
                    aCols[nLin,GDFieldPos("C6_XVCOF")] - ;
                    aCols[nLin,GDFieldPos("C6_XVIRPJC")] - ;
                    aCols[nLin,GDFieldPos("C6_XVICMS ")]  - ;
                    aCols[nLin,GDFieldPos("C6_XVCOMIS")] -  ;
                    aCols[nLin,GDFieldPos("C6_XVCOMD")] - ;
                    aCols[nLin,GDFieldPos("C6_XVCOMG")] - ;
                    aCols[nLin,GDFieldPos("C6_XVCONTR")]  - ;
                    aCols[nLin,GDFieldPos("C6_XVFRETE")] 
        
        nPmc   := Round((nValMC/aCols[nLin,GDFieldPos("C6_PRCVEN")]*100),2)

        nValLb := aCols[nLin,GDFieldPos("C6_PRCVEN")] -;
                    aCols[nLin,GDFieldPos("C6_XCUSTO")] -;
                    aCols[nLin,GDFieldPos("C6_XVPIS")]  -;
                    aCols[nLin,GDFieldPos("C6_XVCOF")] -; 
                    aCols[nLin,GDFieldPos("C6_XVIRPJC")] -; 
                    aCols[nLin,GDFieldPos("C6_XVICMS ")] -;
                    aCols[nLin,GDFieldPos("C6_XVCOMIS")] -;
                    aCols[nLin,GDFieldPos("C6_XVCOMD")] -;
                    aCols[nLin,GDFieldPos("C6_XVCOMG")] -;
                    aCols[nLin,GDFieldPos("C6_XVCONTR")] -;
                    aCols[nLin,GDFieldPos("C6_XVFRETE")] -;
                    aCols[nLin,GDFieldPos("C6_XVMKT")] -;
                    aCols[nLin,GDFieldPos("C6_XVDESPF")] 
                    /*aCols[nLin,GDFieldPos("C6_XVALIND")] -;
                    aCols[nLin,GDFieldPos("C6_XVADM")] -;
                    aCols[nLin,GDFieldPos("C6_XVALTRA")] -;
                    aCols[nLin,GDFieldPos("C6_XVALGEG")] -;
                    aCols[nLin,GDFieldPos("C6_XVALCML")] -;
                    aCols[nLin,GDFieldPos("C6_XVMGERR")]*/

        nPlb := Round((nValLB/aCols[nLin,GDFieldPos("C6_PRCVEN")]*100),2)

        aCols[nLin,GDFieldPos("C6_XPLB")]    := nPlb
        aCols[nLin,GDFieldPos("C6_XPMC")]    := nPmc

        //Campos para analise de MC/LB
        If MV_PAR08 == 1 .Or. lTudo
            
            M->C5_XVMARKE += round(aCols[nLin,GDFieldPos("C6_XVMKT")],2) * aCols[nLin,GDFieldPos("C6_QTDVEN")]
            M->C5_XVMGERR += aCols[nLin,GDFieldPos("C6_XVMGERR")] * aCols[nLin,GDFieldPos("C6_QTDVEN")]
            M->C5_XVMANGA += aCols[nLin,GDFieldPos("C6_XVMANGA")] * aCols[nLin,GDFieldPos("C6_QTDVEN")]
            M->C5_XVDESPF += aCols[nLin,GDFieldPos("C6_XVDESPF")] * aCols[nLin,GDFieldPos("C6_QTDVEN")]
            M->C5_XVCOMD  += aCols[nLin,GDFieldPos("C6_XVCOMD")] * aCols[nLin,GDFieldPos("C6_QTDVEN")]
            M->C5_XVCOMG  += aCols[nLin,GDFieldPos("C6_XVCOMG")] * aCols[nLin,GDFieldPos("C6_QTDVEN")]
            M->C5_XVIRPJC += aCols[nLin,GDFieldPos("C6_XVIRPJC")] * aCols[nLin,GDFieldPos("C6_QTDVEN")]
            M->C5_XVCOF   += aCols[nLin,GDFieldPos("C6_XVCOF")] * aCols[nLin,GDFieldPos("C6_QTDVEN")]
            M->C5_XVPIS   += aCols[nLin,GDFieldPos("C6_XVPIS")] * aCols[nLin,GDFieldPos("C6_QTDVEN")]
            M->C5_XVICMS  += aCols[nLin,GDFieldPos("C6_XVICMS")] * aCols[nLin,GDFieldPos("C6_QTDVEN")]
            M->C5_XVCUSTO += aCols[nLin,GDFieldPos("C6_XCUSTO")] * aCols[nLin,GDFieldPos("C6_QTDVEN")]
            M->C5_XVFRETE += aCols[nLin,GDFieldPos("C6_XVFRETE")] * aCols[nLin,GDFieldPos("C6_QTDVEN")]
            M->C5_XVCONTR += aCols[nLin,GDFieldPos("C6_XVCONTR")] * aCols[nLin,GDFieldPos("C6_QTDVEN")]
            M->C5_XVCOMIS += aCols[nLin,GDFieldPos("C6_XVCOMIS")] * aCols[nLin,GDFieldPos("C6_QTDVEN")]
            M->C5_ZTOTPED += aCols[nLin,GDFieldPos("C6_VALOR")]
            M->C5_XPICMS  := aCols[nLin,GDFieldPos("C6_XPICMS ")]

            M->C5_XVALTRA += aCols[nLin,GDFieldPos("C6_XVALTRA")] * aCols[nLin,GDFieldPos("C6_QTDVEN")]
            M->C5_XVALGEG += aCols[nLin,GDFieldPos("C6_XVALGEG")] * aCols[nLin,GDFieldPos("C6_QTDVEN")]
            M->C5_XVALIND += aCols[nLin,GDFieldPos("C6_XVALIND")] * aCols[nLin,GDFieldPos("C6_QTDVEN")]
            M->C5_XVALCML += aCols[nLin,GDFieldPos("C6_XVALCML")] * aCols[nLin,GDFieldPos("C6_QTDVEN")]
            M->C5_XVALADM   += aCols[nLin,GDFieldPos("C6_XVADM")]   * aCols[nLin,GDFieldPos("C6_QTDVEN")]
            M->C5_XPFRETE := nPFrete
            
        EndIf

        If nLin > 0 .And. nLin <= Len(aCols)
            aCols[nLin,GDFieldPos("C6_XCUSTOS")] := round(aCols[nLin,GDFieldPos("C6_QTDVEN")] * SB1->B1_ZZVLIND, 2)
        Else
            FWLogMsg("Erro: nLin inválido. Valor: " + cValToChar(nLin))
        EndIf

        //------   Refaz Campos de calculo antigos MB ------ 
        aCols[nLin,GDFieldPos("C6_XCUSTOS")] := round(aCols[nLin,GDFieldPos("C6_QTDVEN")]  * SB1->B1_ZZVLIND,2)
        aCols[nLin,GDFieldPos("C6_XDESPFX")] := round(aCols[nLin,GDFieldPos("C6_VALOR")]   * 0.15 ,2)
        aCols[nLin,GDFieldPos("C6_XIRCSLL")] := round(aCols[nLin,GDFieldPos("C6_VALOR")]   * 0.03 ,2)
        aCols[nLin,GDFieldPos("C6_XMANGA")]  := round(aCols[nLin,GDFieldPos("C6_VALOR")]   * 0    ,2)
        aCols[nLin,GDFieldPos("C6_XMGERRO")] := round(aCols[nLin,GDFieldPos("C6_VALOR")]   * 0.01 ,2)
        aCols[nLin,GDFieldPos("C6_XMARKET")] := round(aCols[nLin,GDFieldPos("C6_VALOR")]   * 0.02 ,2)
        aCols[nLin,GDFieldPos("C6_XVLCOFI")] := round( (aCols[nLin,GDFieldPos("C6_VALOR")] * (1-(nIcm/100))) * (nAliqCof/100), 2 )
        aCols[nLin,GDFieldPos("C6_XVLPIS")]  := round( (aCols[nLin,GDFieldPos("C6_VALOR")] * (1-(nIcm/100))) * (nAliqPis/100), 2 )
        aCols[nLin,GDFieldPos("C6_XVLICMS")] := round(aCols[nLin,GDFieldPos("C6_VALOR")]   * (nIcm/100), 2)
        aCols[nLin,GDFieldPos("C6_ZVALCOM")] := round(aCols[nLin,GDFieldPos("C6_VALOR")]   * (aCols[nLin,GDFieldPos("C6_COMIS1")]/100) ,2)

        nResult := 	round(aCols[nLin,GDFieldPos("C6_VALOR")]   - ; //Total do Pedido
        aCols[nLin,GDFieldPos("C6_XCUSTOS")] - ; //Custo de produtos
        aCols[nLin,GDFieldPos("C6_ZFRETE")] -  ; //Valor do Frete
        aCols[nLin,GDFieldPos("C6_ZVALCOM")] - ; //Valor da comissï¿½o
        aCols[nLin,GDFieldPos("C6_XVLCOMG")] - ; //Valor da comissï¿½o Gerencia
        aCols[nLin,GDFieldPos("C6_XVLCOMD")] - ; //Valor da comissï¿½o Diretoria
        aCols[nLin,GDFieldPos("C6_XDESPFX")] - ; //Despesas Fixas
        aCols[nLin,GDFieldPos("C6_XIRCSLL")] - ; //Ir e Csll sobre o total
        aCols[nLin,GDFieldPos("C6_XMGERRO")] - ; //Marketing
        aCols[nLin,GDFieldPos("C6_XMARKET")] - ; //Margem de erro
        aCols[nLin,GDFieldPos("C6_XMANGA")]  - ; //Manga
        aCols[nLin,GDFieldPos("C6_XVERBA")]  - ; //Verba
        aCols[nLin,GDFieldPos("C6_XVLICMS")] - ; //Valor de ICMS
        aCols[nLin,GDFieldPos("C6_XVLCOFI")] - ; //Valor de Cofins
        aCols[nLin,GDFieldPos("C6_XVLPIS")],2) 	  //Valor do PIS

        aCols[nLin,GDFieldPos("C6_XRESULT")] := round( (nResult / aCols[nLin,GDFieldPos("C6_VALOR")]) * 100,2)

        If MV_PAR08 == 1 .Or. lTudo
            //M->C5_ZTOTPED	+=	aCols[nLin,GDFieldPos("C6_VALOR")]
            M->C5_XVLRBRU	+=	aCols[nLin,GDFieldPos("C6_XVLRBRU")]
            M->C5_XCUSTO	+=	aCols[nLin,GDFieldPos("C6_XCUSTOS")]
            M->C5_XFRETE	+=	aCols[nLin,GDFieldPos("C6_ZFRETE")]
            M->C5_XDESPFX	+=	aCols[nLin,GDFieldPos("C6_XDESPFX")]
            M->C5_XICMS		+=	aCols[nLin,GDFieldPos("C6_XVLICMS")]
            M->C5_XPIS		+=	aCols[nLin,GDFieldPos("C6_XVLPIS")]
            M->C5_XCOFINS	+=	aCols[nLin,GDFieldPos("C6_XVLCOFI")]
            M->C5_XIRCSLL	+=	aCols[nLin,GDFieldPos("C6_XIRCSLL")]
            M->C5_XMGERRO	+=	aCols[nLin,GDFieldPos("C6_XMGERRO")]
            M->C5_XMARKET	+=	aCols[nLin,GDFieldPos("C6_XMARKET")]
            M->C5_XVERBA	+=	aCols[nLin,GDFieldPos("C6_XVERBA")]
            M->C5_XMANGA	+=	aCols[nLin,GDFieldPos("C6_XMANGA")]
            M->C5_XBASCOM	+=	aCols[nLin,GDFieldPos("C6_ZBASCOM")]
            M->C5_XVLCOMI	+=	aCols[nLin,GDFieldPos("C6_ZVALCOM")]
            M->C5_XVLCOMG	+=	aCols[nLin,GDFieldPos("C6_XVLCOMG")]
            M->C5_XVLCOMD	+=	aCols[nLin,GDFieldPos("C6_XVLCOMD")]

        EndIf

    Endif

Next nLin

If MV_PAR08 == 1 .Or. ltudo   
    //Calcula Valores Finais
    nC5ValMc := M->C5_ZTOTPED - M->C5_XVCUSTO - M->C5_XVFRETE - M->C5_XVCOMIS - M->C5_XVCOMD - M->C5_XVCOMG - M->C5_XVICMS - M->C5_XVPIS - M->C5_XVCOF - M->C5_XVIRPJC -  M->C5_XVCONTR  
    nC5ValLb := M->C5_ZTOTPED - M->C5_XVCUSTO - M->C5_XVFRETE - M->C5_XVCOMIS - M->C5_XVCOMD - M->C5_XVCOMG - M->C5_XVICMS - M->C5_XVPIS - M->C5_XVCOF - M->C5_XVIRPJC -  M->C5_XVCONTR  - M->C5_XVDESPF - M->C5_XVMGERR - M->C5_XVMARKE - M->C5_XVMANGA - M->C5_XVALGEG - M->C5_XVALTRA - M->C5_XVALCML - M->C5_XVALIND - M->C5_XVALADM

    M->C5_XPMC := Round((nC5ValMc/M->C5_ZTOTPED*100),2)
    M->C5_XPLB := Round((nC5ValLb/M->C5_ZTOTPED*100),2)

    //Calcumo Valores Antigos
    xnResult :=	M->C5_ZTOTPED - (M->C5_XFRETE + M->C5_XVLCOMI + M->C5_XVLCOMG + M->C5_XVLCOMD + M->C5_XCUSTO + 	M->C5_XICMS	 + 	M->C5_XPIS + M->C5_XCOFINS + M->C5_XDESPFX + M->C5_XIRCSLL + M->C5_XVERBA + M->C5_XMANGA + 	M->C5_XMGERRO + M->C5_XMARKET )
    
    If M->C5_ZTOTPED > 0
        M->C5_XRESULT	:=	ROUND((xnResult / M->C5_ZTOTPED) * 100, 2)
    Endif
    
EndIf

Return()


User Function xRecalMc(cFilPv, cNumPv)

Local nAliqPIs    := GetNewPar( 'MV_TXPIS' ,0)
Local nAliqCof    := GetNewPar( 'MV_TXCOFIN' ,0)
Local aEstadosIcm :={'AC', 0.07, 'AL', 0.07, 'AM', 0.07, 'AP', 0.07, 'BA', 0.07, 'CE', 0.07, 'DF', 0.07, 'ES', 0.07, 'EX', 0.07, 'GO', 0.07, 'MA', 0.07, 'MG', 0.12, 'MS', 0.07, 'MT', 0.07, 'PA', 0.07, 'PB', 0.07, 'PE', 0.07, 'PI', 0.07, 'PR', 0.12, 'RJ', 0.12, 'RN', 0.07, 'RO', 0.07, 'RR', 0.07, 'RS', 0.12, 'SC', 0.12, 'SE', 0.07, 'SP', 0.18, 'TO', 0.07}
Local nContra     := 0
Local nDespFx     := GetNewPar( 'MV_NDESPFX' ,0.15)
Local nMgErro     := GetNewPar( 'MV_NMGERRO' ,0.01)
Local nManga      := GetNewPar( 'MV_NMANGA' ,0)

Local nPComG   := GetNewPar( 'MV_NCOMGMG',0.06)
Local nPcomD   := GetNewPar( 'MV_NCOMDMG',0.06)
Local nPBdgMkt := GetNewPar( 'MV_NMARKET',0.02)
Local nPBdgAdm := GetNewPar( 'MV_NADMMG' ,0)
Local nPBdgCml := GetNewPar( 'MV_NCMLMG' ,0)
Local nPBdgIND := GetNewPar( 'MV_NINDMG' ,0)
Local nPBdgTrp := GetNewPar( 'MV_NTRPMG ',0)
Local nPBdgGEG := GetNewPar( 'MV_NGEGMG' ,0)

Local nValcom := 0
Local nValPis := 0
Local nPFrete := 0

Local aArea := GetArea()

Default lTudo := .F.
Conout('[RecalcLL] Inicio do processo de recalculo LL ' )

ProcRegua(3)

dbSelectArea('SC5')
dbSetOrder(1)
If dbSeek(cFilPv+cNumPv)

    If SC5->C5_FILIAL == "02"  
        nAliqPIs := 0.65
        nAliqCof := 3
        nPBdgIND := 0
    EndIf

    //Avaliação de percentual de contrato...
    dbSelectArea('SA1')
    dbSetOrder(1)
    If dbSeek(xFilial('SA1') + SC5->C5_CLIENT + SC5->C5_LOJACLI)
        //Valida Verbas cadastradas na AOB
        dbSelectArea('AOB')
        dbSetOrder(2)
        If dbSeek(xFilial('AOB') + 'SA1'+ SA1->A1_FILIAL + SC5->C5_CLIENTE + SC5->C5_LOJACLI)
            While !AOB->(Eof()) .And. AllTrim(AOB->AOB_ENTIDA+AOB->AOB_CHAVE) =="SA1"+SA1->A1_FILIAL + SC5->C5_CLIENTE + SC5->C5_LOJACLI
                If AOB->AOB_XVIGEN >= Date()
                    nContra += AOB->AOB_XPERCE
                EndIf
                AOB->(dbSkip())
            EndDo
        EndIf
        If SC5->C5_FRETEMB == '2'
            nxFrete := Tabela("ZY",SA1->A1_EST,.f.)
            nPFrete := Val(nxFrete)
        ElseIf SC5->C5_FRETEMB $ '1/3' //CIF Redespacho ou Fob Redespacho
            nPFrete := 5
        EndIf
    EndIf

        
    nTotCusto  := 0
    nTotFrete  := 0
    nTotComiss := 0
    nTotComD   := 0
    nTotComG   := 0
    nTotICMS   := 0
    nTotPIS    := 0
    nTotCof    := 0
    nTotIrpj   := 0
    nTotMO     := 0
    nTotAdm    := 0
    nTotMkt    := 0
    nTotCml    := 0
    nTotInd    := 0
    nTotTransp := 0
    nTotGEG    := 0
    nTotMGE    := 0
    nTotManga  := 0
    nTotContra := 0
    nTotPed    := 0 

    dbSelectArea('SC6')
    dbSetOrder(1)
    If dbSeek(SC5->C5_FILIAL+SC5->C5_NUM)

        While !SC6->(Eof()) .and. SC6->C6_FILIAL+SC6->C6_NUM == SC5->C5_FILIAL+SC5->C5_NUM

            dbSelectArea('SB1')
            dbSetOrder(1)
            dbSeek(xFilial('SB1') + SC6->C6_PRODUTO )
        
            IncProc('Recalculando Item '+AllTrim(SB1->B1_COD)+' '+SB1->B1_DESC)
            If FunName()=="RPC"
                Conout('[CALCULO MARGEM] Recalculando Item '+AllTrim(SB1->B1_COD)+' '+alltrim(SB1->B1_DESC))
            EndIf

            nVenda := SC6->C6_PRCVEN
            nPosIcm := aScan(aEstadosICM,{|x| Transform(x, '@E' ) == SA1->A1_EST})

            If nPosIcm == 0
                nPosIcm := 1
            EndIf

            nIcm    := aEstadosIcm[nPosIcm + 1]*100

            RecLock('SC6',.F.)
            SC6->C6_XCUSTO  := SB1->B1_ZZVLIND
            SC6->C6_XPFRETE := nPFrete
            SC6->C6_XVFRETE := nVenda*(nPFrete/100)
            SC6->C6_XPCOMIS := SC6->C6_COMIS1
            SC6->C6_XVCOMIS := nVenda*(SC6->C6_COMIS1/100)
            SC6->C6_XVCOMD  := nVenda*(nPComD/100)
            SC6->C6_XVCOMG  := nVenda*(nPComG/100)
            SC6->C6_XPICMS  := nIcm
            SC6->C6_XVICMS  := nVenda*(nIcm/100)
            SC6->C6_XVPIS   := (nVenda * (1-(nIcm/100)) )*(nAliqPIs/100)
            SC6->C6_XVCOF   := (nVenda * (1-(nIcm/100)) )*(nAliqCof/100)
            SC6->C6_XVIRPJC := (nVenda * (1-(nIcm/100)) )*0.0308
            SC6->C6_XVCONTR := nVenda*(nContra/100)
            SC6->C6_XVMKT   := nVenda * (nPBdgMkt/100)
            SC6->C6_XVMARKE := nVenda * (nPBdgMkt/100)
            SC6->C6_XVDESPF := nVenda * (nDespFx/100)
            SC6->C6_XVMGERR := nVenda * (nMgErro/100)
            SC6->C6_XVMANGA := nVenda * 0
            SC6->C6_XVALMO  := nVenda * (nDespFx/100)
            SC6->C6_XVALGEG := nVenda *(nPBdgGEG/100)
            SC6->C6_XVALTRA := nVenda * (nPBdgTrp/100)
            SC6->C6_XVALIND := nVenda * (nPBdgIND/100)
            SC6->C6_XVALCML := nVenda * (nPBdgCml/100)
            SC6->C6_XVADM   := nVenda * (nPBdgAdm/100)
            
            nValMc := SC6->C6_PRCVEN - SC6->C6_XCUSTO - SC6->C6_XVPIS  -  SC6->C6_XVCOF -   SC6->C6_XVIRPJC - SC6->C6_XVICMS -  SC6->C6_XVCOMIS -   SC6->C6_XVCOMD -  SC6->C6_XVCOMG -  SC6->C6_XVCONTR -  SC6->C6_XVFRETE 
            nPmc   := Round((nValMC/SC6->C6_PRCVEN*100),2)

            nValLb := SC6->C6_PRCVEN - SC6->C6_XCUSTO - SC6->C6_XVPIS - SC6->C6_XVCOF - SC6->C6_XVIRPJC - SC6->C6_XVICMS - SC6->C6_XVCOMIS - SC6->C6_XVCOMD - SC6->C6_XVCOMG - SC6->C6_XVCONTR - SC6->C6_XVFRETE - SC6->C6_XVMKT - SC6->C6_XVDESPF - SC6->C6_XVALIND -;
                    SC6->C6_XVADM- SC6->C6_XVALTRA - SC6->C6_XVALGEG - SC6->C6_XVALCML - SC6->C6_XVMGERR

            nPlb := Round((nValLB/SC6->C6_PRCVEN*100),2)

            SC6->C6_XPLB := nPlb
            SC6->C6_XPMC := nPmc

            Msunlock('SC6')

            nTotCusto  += SC6->C6_XCUSTO*SC6->C6_QTDVEN
            nTotFrete  += SC6->C6_XVFRETE*SC6->C6_QTDVEN
            nTotComiss += SC6->C6_XVCOMIS*SC6->C6_QTDVEN
            nTotComD   += SC6->C6_XVCOMD*SC6->C6_QTDVEN
            nTotComG   += SC6->C6_XVCOMG*SC6->C6_QTDVEN
            nTotICMS   += SC6->C6_XVICMS*SC6->C6_QTDVEN
            nTotPIS    += SC6->C6_XVPIS*SC6->C6_QTDVEN
            nTotCof    += SC6->C6_XVCOF*SC6->C6_QTDVEN
            nTotIrpj   += SC6->C6_XVIRPJC*SC6->C6_QTDVEN
            nTotMO     += SC6->C6_XVDESPF*SC6->C6_QTDVEN
            nTotAdm    += SC6->C6_XVADM*SC6->C6_QTDVEN
            nTotMkt    += SC6->C6_XVMARKE*SC6->C6_QTDVEN
            nTotCml    += SC6->C6_XVALCML*SC6->C6_QTDVEN
            nTotInd    += SC6->C6_XVALIND*SC6->C6_QTDVEN
            nTotTransp += SC6->C6_XVALTRA*SC6->C6_QTDVEN
            nTotGEG    += SC6->C6_XVALGEG*SC6->C6_QTDVEN
            nTotMGE    += SC6->C6_XVMGERR*SC6->C6_QTDVEN
            nTotManga  += SC6->C6_XVMANGA*SC6->C6_QTDVEN
            nTotContra += SC6->C6_XVCONTR*SC6->C6_QTDVEN
            nTotPed    += SC6->C6_VALOR

            SC6->(dbSkip())
        Enddo

    EndIf

    Reclock('SC5',.F.)

    SC5->C5_ZTOTPED := nTotPed
    SC5->C5_XVMARKE := nTotMkt
    SC5->C5_XVMARKE := nTotMkt
    SC5->C5_XVMGERR := nTotMGE
    SC5->C5_XVMANGA := nTotManga
    SC5->C5_XVDESPF := nTotMO
    SC5->C5_XVCOMD  := nTotComD
    SC5->C5_XVCOMG  := nTotComG
    SC5->C5_XVIRPJC := nTotIrpj
    SC5->C5_XVCOF   := nTotCof
    SC5->C5_XVPIS   := nTotPIS
    SC5->C5_XVICMS  := nTotICMS
    SC5->C5_XVCUSTO := nTotCusto
    SC5->C5_XVFRETE := nTotFrete
    SC5->C5_XVCONTR := nTotContra
    SC5->C5_XVCOMIS := nTotComiss
    SC5->C5_XPICMS  := nIcm
    SC5->C5_XVALTRA := nTotTransp
    SC5->C5_XVALGEG := nTotGEG
    SC5->C5_XVALIND := nTotInd
    SC5->C5_XVALCML := nTotCml
    SC5->C5_XVALADM := nTotAdm
    SC5->C5_XPFRETE := nPFrete

    //Calcula Valores Finais
    nC5ValLL := SC5->C5_ZTOTPED - SC5->C5_XVCUSTO - SC5->C5_XVFRETE - SC5->C5_XVCOMIS - SC5->C5_XVCOMD - SC5->C5_XVCOMG - SC5->C5_XVICMS - SC5->C5_XVPIS - SC5->C5_XVCOF - SC5->C5_XVIRPJC -  SC5->C5_XVCONTR - SC5->C5_XVDESPF - SC5->C5_XVALADM - SC5->C5_XVMARKE;
                - SC5->C5_XVALCML - SC5->C5_XVALIND - SC5->C5_XVALTRA - SC5->C5_XVALGEG - SC5->C5_XVMGERR

    SC5->C5_XPMC := Round((nC5Valll/SC5->C5_ZTOTPED*100),2)
    SC5->C5_XPLB := Round((nC5ValLl/SC5->C5_ZTOTPED*100),2)
    If SC5->C5_ZTOTPED > 0
        SC5->C5_XRESULT	:=	ROUND((nC5Valll / SC5->C5_ZTOTPED) * 100, 2)
    Endif
        
    MsUnlock('SC5')
    Conout('[RecalcLL] Final do processo de recalculo LL' )
    
EndIf

RestArea(aArea)
Return()


User Function TstRecalc()

Local cQuery := ""
Local cAlias := ""
Local nReg := 0

If Empty(FunName())
    MsgRun("Preparando Ambiente","Dev" , { || RPCSetEnv( '01', '01', ,,,, {}) } ) 
EndIf

cQuery := "SELECT C5_FILIAL FILIAL, C5_NUM PEDIDO "
cQuery += "FROM SC5010 SC5 " 
cQuery += "WHERE C5_FILIAL = '01' and C5_NOTA !='         ' "
cQuery += "AND C5_EMISSAO BETWEEN '20240201' AND '20240231' "
cQuery += "AND SC5.D_E_L_E_T_= ' ' "  

cAlias   := MpSysOpenQuery(cQuery)

While !(calias)->(Eof())
    U_xRecalMc((calias)->FILIAL, (cAlias)->PEDIDO)
    (cAlias)->(dbSkip())
    nReg++
    Conout('[Processamento Calculo LL] - Processado Registro '+ (cAlias)->PEDIDO+' '+Transform(nReg,'@E 99,999'))
EndDo
(cAlias)->(DBCloseArea())


Return()

User Function MbAvContr()

Local aArea := Getarea()
Local nContra := 0
Local cContra := ''
Local oNomCli 
Local aHeader := {}
Local aCols := {}

dbSelectArea('SA1')
dbSetOrder(1)
If dbSeek(xFilial('SA1')+M->C5_CLIENT+M->C5_LOJACLI)
    //Valida Verbas cadastradas na AOB
    dbSelectArea('AOB')
    dbSetOrder(2)
    If dbSeek(xFilial('AOB')+'SA1'+SA1->A1_FILIAL+M->C5_CLIENTE + M->C5_LOJACLI)
        While !AOB->(Eof()) .And. AllTrim(AOB->AOB_ENTIDA+AOB->AOB_CHAVE) =="SA1"+SA1->A1_FILIAL+M->C5_CLIENTE + M->C5_LOJACLI
            If AOB->AOB_XVIGEN >= Date()
                nContra += AOB->AOB_XPERCE
                cContra += AllTrim(AOB->AOB_CONTEU)+' '+Transform(AOB->AOB_XPERCE,'@E 99.9%')+'<br>'
                aAdd(acols,{AllTrim(AOB->AOB_TITULO),Transform(AOB->AOB_XPERCE,'@E 99.9%'),dtoc(AOB->AOB_XVIGEN),AllTrim(AOB->AOB_CONTEU) })
            EndIf
            AOB->(dbSkip())
        EndDo
    EndIf
EndIf

If nContra > 0
    aAdd(aCols,{'TOTAL',Transform(nContra,'@E 99.9%'),' ',' ' })
    
    //MsgInfo('Cliente '+AllTrim(SA1->A1_NOME) +' Com verda de contrato ativa.<br><b>'+cContra+'Total: '+Transform(nContra,'@E 99.9%'),'Controle de Verbas MB' )
    dbSelectArea('SA1')
    dbSetOrder(1)
    dbSeek(xFilial('SA1')+M->C5_CLIENT+M->C5_LOJACLI)
    
    DEFINE MSDIALOG oDlgcontr FROM	09,0 TO 30,85 TITLE "Controle de Verbas MB" OF oMainWnd
    aHeader	:= {"Tipo","%","Vigência","Obs"}
    //oLbx := RDListBox(3.5, .42, 264, 70, aCols, aHeader,{38,51,51,11,50,63}) 
    oLbx := RDListBox(1.8, .42, 334, 100, aCols, aHeader,{10,10,10,100}) 
    @ 005,02 MSGET oNomCli VAR SA1->A1_NOME	SIZE 150,09 OF oDlgContr PIXEL When .F.
    ACTIVATE MSDIALOG oDlgcontr CENTERED

EndIf

Restarea(aArea)

M->C5_XPCONTR := nContra

GetDRefresh()

Return(.T.)
