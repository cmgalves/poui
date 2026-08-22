#INCLUDE "PROTHEUS.CH"
#INCLUDE "COLORS.CH"
#INCLUDE "RPTDEF.CH"
#INCLUDE "FWPrintSetup.ch"

#DEFINE  NXTLIN     20          // Espaço entre linhas
#DEFINE  LMTLIN     800         // Linha limite de impressao

User Function OPMB(_cOP,_nCav,_nCiclo, _Recurso)

Local lAdjustToLegacy := .F. 
Local lDisableSetup  := .T.
Local cNomeArq     := ""//"OS-"+GravaData(SZ1->Z1_DATINI,.F.,8)+'-'+ SZ1->Z1_COD +'-' + AllTrim(Posicione('SA1',1,xFilial('SA1')+SZ1->(Z1_CLIENT+Z1_LOJA),'A1_NREDUZ'))
Local nLin         := 0
Local nTamTxt      := 0
Local cPerg        := "OPMB"
Local cOper        := ""
Local cOp          := _cOP
Local nCav         := _nCav
Local nCiclo       := _nCiclo
Local nRecurso      := _Recurso
Local nPag         := 1
Local nX           := 0
Local cHora        := "00:00"
Private nMO        := 0
PRIVATE oPrint     
Private oFont09    := TFont():New('Arial',,-09,.F.)
Private oFont09N   := TFont():New('Arial',,-09,.T.)
Private oFont11    := TFont():New('Arial',,-11,.F.)
Private oFont11N   := TFont():New('Arial',,-11,.T.)
Private oFont12    := TFont():New('Arial Black',,-12,.F.)
Private oFont14    := TFont():New('Arial Black',,-14,.F.)
Private oFont14N   := TFont():New('Arial Black',,-14,.T.)
Private oFont15    := TFont():New('Arial Black',,-15,.F.)
Private oFont15N   := TFont():New('Arial Black',,-15,.T.)
Private oFont16    := TFont():New('Arial Black',,-16,.F.)
Private oFont16N   := TFont():New('Arial Black',,-16,.T.)
Private oFont18    := TFont():New('Arial Black',,-18,.F.)
Private oFont18N   := TFont():New('Arial Black',,-18,.T.)
Private oFont20    := TFont():New('Arial Black',,-20,.F.)
Private oFont20N   := TFont():New('Arial Black',,-20,.T.)
Private oFont25    := TFont():New('Arial Black',,-25,.F.)
Private oFont25N   := TFont():New('Arial Black',,-25,.T.)
PRIVATE oBrush1
PRIVATE oBrush2
Private lAliasInDic := .T.
DEFAULT _lView := .T.
If Empty(cOP)
    If !Pergunte(cPerg, .T.)
        Return (.T.)
    EndIf
    cOP := MV_PAR01
else
    MV_PAR01 := cOP
EndIf
DbSelectArea("SC2")
DbSetOrder(1)
DbSeek(xFilial("SC2")+MV_PAR01)
cNomeArq := "OP"+SC2->(C2_NUM+C2_ITEM+C2_SEQUEN)

oPrint:= FWMSPrinter():New(cNomeArq, IMP_PDF, lAdjustToLegacy, ,lDisableSetup)
oPrint:cPathPDF := "c:\temp\"
oPrint:StartPage()
cLg := GetSrvProfString("Startpath","")
oPrint:Line(010,010,010,550, , "-4") // Linha horizontal
oPrint:SayBitmap(015,020, cLg+"LGMID01.png", 035, 030)
oPrint:Say(035,100, OemToAnsi("ORDEM DE PRODUÇÃO"), oFont25N, CLR_BLACK )
oPrint:Say(055,210, OemToAnsi(nRecurso), oFont25N, CLR_BLACK )
oPrint:QrCode(055,370,SC2->(C2_NUM+C2_ITEM+C2_SEQUEN), 40) //QRcode OP

oPrint:Say(025,470, DTOC(Date()), oFont09, CLR_BLACK )
oPrint:Say(025,520, Time(), oFont09, CLR_BLACK )
oPrint:Say(035,470, OemToAnsi("Página:")+Transform(nPag, "@E 99"), oFont09, CLR_BLACK )
oPrint:Line(060,010,060,550, , "-4") // Linha horizontal

oPrint:Say(080,020, OemToAnsi('OP:'), oFont14, CLR_BLACK )
oPrint:Say(080,050, SC2->(C2_NUM+C2_ITEM+C2_SEQUEN), oFont14, CLR_BLACK )

oPrint:Say(080,200, OemToAnsi('Qtde:'), oFont16, CLR_BLACK )
oPrint:Say(080,240, TRANSFORM(SC2->C2_QUANT,"@E 999,999,999")    , oFont16, CLR_BLACK )

oPrint:Say(080,420, OemToAnsi('Emissão:'), oFont14, CLR_BLACK )
oPrint:Say(080,490, DTOC(SC2->C2_EMISSAO), oFont14, CLR_BLACK )

oPrint:QrCode(125,015,SC2->C2_PRODUTO, 40) //QRcode Produto

DbSelectArea("SB1")
DbSetOrder(1)
DbSeek(xFilial("SB1")+SC2->C2_PRODUTO)
oPrint:Say(100,070, OemToAnsi('Produto:'), oFont14, CLR_BLACK )
oPrint:Say(100,130,Alltrim(SC2->C2_PRODUTO), oFont14, CLR_BLACK )
oPrint:Say(100,240," - "+Alltrim(SB1->B1_DESC), oFont14, CLR_BLACK )

oPrint:Say(120,070, OemToAnsi('Operação:'), oFont14, CLR_BLACK )
Do CASE 
    Case SB1->B1_ZZMONTA == '1'
	    cOper := 'Produção'
    Case SB1->B1_ZZMONTA == '2'
        cOper := 'Embalagem'
    Case SB1->B1_ZZMONTA == '3'
        cOper := 'Area PI'
    OTHERWISE
        cOper := 'SEM DEF'
ENDCASE
oPrint:Say(120,140,cOper, oFont14, CLR_BLACK )

oPrint:Say(120,220, OemToAnsi('Tipo:'), oFont14, CLR_BLACK )
oPrint:Say(120,250, SB1->B1_TIPO, oFont14, CLR_BLACK )

oPrint:Say(120,300, OemToAnsi('Arm:'), oFont14, CLR_BLACK )
oPrint:Say(120,330, SC2->C2_LOCAL, oFont14, CLR_BLACK )

oPrint:Say(120,420, OemToAnsi('Embalagem com: '), oFont14, CLR_BLACK )
oPrint:Say(120,490, TRANSFORM(SB1->B1_CONV,"@E 999,999,999")    , oFont14, CLR_BLACK )

oPrint:Say(140,020, OemToAnsi('Num de Cav:'), oFont14, CLR_BLACK )
oPrint:Say(140,110, Transform(nCav, "@E 99"), oFont14, CLR_BLACK )

oPrint:Say(140,220, OemToAnsi('Ciclo Pad:'), oFont14, CLR_BLACK )
oPrint:Say(140,290, Transform(nCiclo, "@E 99"), oFont14, CLR_BLACK )

/* Calculo da Hora
((Seg/Hora = 3600) / ciclo) * Cavidades) = pc por hora
(Qtde Ordem / pc por hora) / 23.99 Horas

Centesimal para Hora
_nHora := 7,50   //Hora em Cenesimal
_nMin := (_nHora - Int(_nHora))
_nMin := _nMin*60
_nHora := Int(_nHora) + _nMin
Aqui a Hora estará com o conteúdo 7,30
*/
If nCiclo > 0 .and. nCav > 0 
    nPCHora := Round((3600/nCiclo)*nCav,2)
    nHora   := Round(SC2->C2_QUANT/nPCHora,2)
    If nHora == 1.00
        cHora   := "01:00"
    Else
        nMin    := (nHora - Int(nHora))
        nMin    := Int(nMin*60)
        cHora   := StrZero(Int(nHora),2)+":"+Alltrim(Str(nMin))
    EndIf
EndIf
oPrint:Say(140,370, OemToAnsi('Tempo Estimado:'), oFont14, CLR_BLACK )
oPrint:Say(140,480, cHora, oFont14, CLR_BLACK )

oPrint:Say(160,020, OemToAnsi('Peso Produto:'), oFont14, CLR_BLACK )
oPrint:Say(160,100, TRANSFORM(B1_PESBRU,"@E 9999.9999"), oFont14, CLR_BLACK )

nMO := CalCMO(cOP) //CALCULA A MO DE ENERGIA DO PRODUTO É O MESMO QUE O PESO TOTAL

oPrint:Say(160,370, OemToAnsi('Peso Total:'), oFont14, CLR_BLACK )
oPrint:Say(160,450, TRANSFORM(nMO,"@E 999,999.9999"), oFont14, CLR_BLACK )

oPrint:Line(170,010,170,550, , "-4") // Linha horizontal

nLin := 190
oPrint:Say(190,020, OemToAnsi('Obs:'), oFont14, CLR_BLACK )
If !Empty(SC2->C2_OBS)
    nTamTXT := MlCount(SC2->C2_OBS,70)
    For nX:= 1 to nTamTXT 
        oPrint:Say(nLin,070, OemToAnsi(MemoLine(SC2->C2_OBS,70,nX )), oFont14, CLR_BLACK )
        nLin += NXTLIN
    Next nX
EndIf

/*
oPrint:Box (100,050,190,550,   "-6")
//Linhas horizontais
oPrint:Line(115,050,115,550, , "-4")
oPrint:Line(130,050,130,550, , "-4")
oPrint:Line(145,050,145,550, , "-4")
oPrint:Line(160,050,160,550, , "-4")
oPrint:Line(175,050,175,550, , "-4")
//Linhas verticais
oPrint:Line(100,150,190,150, , "-4")
oPrint:Line(100,250,115,250, , "-4")
oPrint:Line(160,250,190,250, , "-4")
oPrint:Line(160,350,190,350, , "-4")
oPrint:Line(160,450,190,450, , "-4")
*/


nLin-=10
oPrint:Line(nLin,010,nLin,550, , "-4") // Linha horizontal
nLin+=020
oPrint:Say(nLin,220, OemToAnsi('MATERIAIS'), oFont25N, CLR_BLACK )
nLin+=010
oPrint:Line(nLin,010,nLin,550, , "-4") // Linha horizontal
nLin+=020
oPrint:Say(nLin,020, OemToAnsi('Itens da OP'), oFont14, CLR_BLACK )
oPrint:Say(nLin,320, OemToAnsi('Tipo'), oFont14, CLR_BLACK )
oPrint:Say(nLin,380, OemToAnsi('Perc%'), oFont14, CLR_BLACK )
oPrint:Say(nLin,480, OemToAnsi('Qtde'), oFont14, CLR_BLACK )
oPrint:Say(nLin,530, OemToAnsi('UM'), oFont14, CLR_BLACK )
nLin+=010
oPrint:Line(nLin,010,nLin,550, , "-4") // Linha horizontal
nLin+=020

DbSelectArea("SD4")
DbSetOrder(2)
DbSeek(xFilial("SD4")+cOP+"  ")
While SD4->(!Eof()) .and. SD4->D4_FILIAL+Alltrim(SD4->D4_OP) == xFilial("SD4")+cOP
    If nLin >= 810
        nPag++
        oPrint:EndPage()        
        oPrint:StartPage()

        oPrint:Line(010,010,010,550, , "-4") // Linha horizontal
        oPrint:SayBitmap(015,020, cLg+"LGMID01.png", 035, 030)
        oPrint:Say(035,100, OemToAnsi("ORDEM DE PRODUÇÃO"), oFont25N, CLR_BLACK )
        oPrint:QrCode(055,370,SC2->(C2_NUM+C2_ITEM+C2_SEQUEN), 40) //QRcode OP

        oPrint:Say(025,470, DTOC(Date()), oFont09, CLR_BLACK )
        oPrint:Say(025,520, Time(), oFont09, CLR_BLACK )
        oPrint:Say(035,470, OemToAnsi("Página:")+Transform(nPag, "@E 99"), oFont09, CLR_BLACK )
        oPrint:Line(060,010,060,550, , "-4") // Linha horizontal

        oPrint:Say(080,020, OemToAnsi('OP:'), oFont14, CLR_BLACK )
        oPrint:Say(080,050, SC2->(C2_NUM+C2_ITEM+C2_SEQUEN), oFont14, CLR_BLACK )

        oPrint:Say(080,200, OemToAnsi('Qtde:'), oFont16, CLR_BLACK )
        oPrint:Say(080,240, TRANSFORM(SC2->C2_QUANT,"@E 999,999,999")    , oFont16, CLR_BLACK )
        nLin:= 100
        oPrint:Line(nLin,010,nLin,550, , "-4") // Linha horizontal
        nLin+=020
        oPrint:Say(nLin,120, OemToAnsi('MATERIAIS-CONTINUAÇÃO...'), oFont25N, CLR_BLACK )
        nLin+=010
        oPrint:Line(nLin,010,nLin,550, , "-4") // Linha horizontal
        nLin+=020
        oPrint:Say(nLin,020, OemToAnsi('Itens da OP'), oFont14, CLR_BLACK )
        oPrint:Say(nLin,320, OemToAnsi('Tipo'), oFont14, CLR_BLACK )
        oPrint:Say(nLin,380, OemToAnsi('Perc%'), oFont14, CLR_BLACK )
        oPrint:Say(nLin,480, OemToAnsi('Qtde'), oFont14, CLR_BLACK )
        oPrint:Say(nLin,530, OemToAnsi('UM'), oFont14, CLR_BLACK )
        nLin+=010
        oPrint:Line(nLin,010,nLin,550, , "-4") // Linha horizontal
        nLin+=020
    EndIf
    
    oPrint:Say(nLin,020, SD4->D4_COD, oFont12, CLR_BLACK )
    oPrint:Say(nLin,320,Alltrim(Posicione("SB1",1,xFilial("SB1")+SD4->D4_COD,"B1_TIPO")), oFont12, ,CLR_BLACK )
    If nMO > 0
        oPrint:Say(nLin,380,TRANSFORM(Round(SD4->D4_QTDEORI/nMO,2)*100,"@E 999.99")+" %" , oFont12, ,CLR_BLACK )
    Else
        oPrint:Say(nLin,380,"0.00 %" , oFont12, CLR_BLACK )
    EndIf
    oPrint:Say(nLin,460,TRANSFORM(SD4->D4_QTDEORI,"@E 999,999.9999") , oFont12, ,CLR_BLACK )
    //oPrint:Say(nLin,430,TRANSFORM(SD4->D4_QUANT,"@E 999,999.9999") , oFont16, CLR_BLACK )
    oPrint:Say(nLin,530,Alltrim(Posicione("SB1",1,xFilial("SB1")+SD4->D4_COD,"B1_UM")), oFont12, ,CLR_BLACK )
    nLin+=015
    oPrint:Say(nLin,020,Alltrim(Posicione("SB1",1,xFilial("SB1")+SD4->D4_COD,"B1_DESC")), oFont14, , CLR_BLUE )
    nLin+=010
    oPrint:Line(nLin,010,nLin,550, , "-4") // Linha horizontal
    nLin+=020
    SD4->(Dbskip())
End
/*
nCol := 010
For i:= 1 To 550
    oPrint:Say(210,nCol,TRANSFORM(nCol,"@E 999,999"), oFont16N, CLR_BLACK )
    nCol += 20
Next i

nLin := 230
For i:=1 To 570
    oPrint:Say(nLin,020,TRANSFORM(nLin,"@E 999,999"), oFont16N, CLR_BLACK )
    nLin += 20
Next i
*/

/*
oPrint:Say(110,252, Posicione('SA1',1,xFilial('SA1')+SZ1->(Z1_CLIENT+Z1_LOJA),'A1_NOME'), oFont12N, CLR_BLACK )
oPrint:Say(125,152, Posicione('SZ2',1,xFilial('SZ2')+SZ1->(Z1_CODPRJ+Z1_CLIENT+Z1_LOJA),'Z2_ASSCLI'), oFont12N, CLR_BLACK )
oPrint:Say(140,152, UsrFullName(SZ1->Z1_USERID)                                        , oFont12N, CLR_BLACK )
oPrint:Say(155,152, DiaSemana(SZ1->Z1_DATINI) +', '+STRZERO(Day(SZ1->Z1_DATINI), 2) + " de " + MesExtenso(SZ1->Z1_DATINI) + " de " + StrZero(Year(SZ1->Z1_DATINI), 4) , oFont12N, CLR_BLACK )
oPrint:Say(185,052,  Transform(Strz((SZ1->Z1_HRINI *100),4),'@R 99:99'), oFont12N, CLR_BLACK )
oPrint:Say(185,152,  Transform(Strz((SZ1->Z1_HRFIM *100),4),'@R 99:99'), oFont12N, CLR_BLACK )
oPrint:Say(185,252,  Transform(Strz((SZ1->Z1_HRTRAN*100),4),'@R 99:99'), oFont12N, CLR_BLACK )
oPrint:Say(185,352,  Transform(Strz((SZ1->Z1_HROUT *100),4),'@R 99:99'), oFont12N, CLR_BLACK )
oPrint:Say(185,452,  Transform(Strz((SZ1->Z1_HRTOT *100),4),'@R 99:99'), oFont12N, CLR_BLACK )

nTamTXT := MlCount(SZ1->Z1_TEXTO)
nLin := 210 
oPrint:Box (nLin,050,nLin + (nTamTXT*NXTLIN) + 20,550,   "-6")
oBrush1 := TBrush():New( , CLR_HGRAY)
oPrint:Fillrect( {nLin+1, 050, nLin+15, 550 }, oBrush1, "-2")
oPrint:Line(nLin+15,050,nLin+15,550, , "-4")

nLin += 5
oPrint:SayAlign(nLin-4, 010, OemToAnsi('Atividades executadas conforme solicitação do cliente / Projeto:'),oFont14N,550,nLin, CLR_WHITE, 2, 0 )
nLin += NXTLIN
nLin += NXTLIN

For nX:= 1 to nTamTXT 
    oPrint:Say(nLin,052, OemToAnsi(MemoLine(SZ1->Z1_TEXTO ,,nX )), oFont12N, CLR_BLACK )
    nLin += NXTLIN
Next nX

oPrint:SayAlign(nLin, 015, OemToAnsi('*Concordo com as atividades e horários acima a ser faturada pelos valores acordados em contrato de prestação de serviço.'),oFont09N,550,nLin, CLR_BLACK, 2, 0 )
nLin += NXTLIN-3
oPrint:SayAlign(nLin, 015, OemToAnsi('*O prazo para contestação das informações desta ordem de serviço é de 48 horas à partir da data de emissão da mesma.'),oFont09N,550,nLin, CLR_BLACK, 2, 0 )

nLin += NXTLIN*4

oPrint:Line(nLin,050,nLin,250 , , "-4")
oPrint:Line(nLin,350,nLin,550 , , "-4")
nLin += NXTLIN
oPrint:Say(nLin,090, AllTrim(UsrFullName(SZ1->Z1_USERID)), oFont12N, CLR_BLACK )

nLin += NXTLIN
oPrint:Say(nLin,090, OemToAnsi('DTM IT Software Solutions'), oFont12N, CLR_BLACK )
oPrint:Say(nLin,430, OemToAnsi('Coord. Cliente'           ), oFont12N, CLR_BLACK )
*/
oPrint:EndPage()
//If _lView
	oPrint:Preview()
//EndIf

FreeObj(oPrint)
Return


Static Function CalCMO(cOP)
Local cQry := ""
Local nVal := 0
cQry := " Select Sum(D4_QTDEORI) AS MO FROM "
cQry +=  RetSqlName("SD4")
cQry += " WHERE " 
cQry += " D4_OP = '"+cOP+"' "
cQry += " AND D4_COD = 'MOD10204' "// MOD ENERGIA
cQry += " AND D_E_L_E_T_ = '' "
DbUseArea(.T., "TOPCONN", TcGenQry(,,cQry), 'TMPMO')
DbSelectArea("TMPMO")
If TMPMO->(!EOF())
    nVal := TMPMO->MO
EndIf
TMPMO->(DbCloseArea())
Return(nVal)
