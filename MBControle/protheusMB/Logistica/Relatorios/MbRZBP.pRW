#Include "Protheus.ch"

User Function MbRZBP()

Private aItens := {}
Private cNumZBP := ZBP->ZBP_NUM

oReport := ReportDef()
oReport:PrintDialog()

Return()

Static Function ReportDef()
Local oReport
Local oSection1
Local oSection2
Local aOrdem := {}	          
Local cPerg := ''    
Local oSection1
Local oSection2

oReport := TReport():New("MBRZBP_"+ZBP->ZBP_NUM+'_'+Replace(Time(),':',''),'Demanda PCP '+ZBP->ZBP_NUM, cPerg, {|oReport| ReportPrint(oReport)},'Demanda PCP '+ZBP->ZBP_NUM )

oReport:SetLandScape(.T.)
oReport:SetTotalInLine(.F.)		//Imprime o total em linha

oSection1 := TRSection():New(oReport,'Demanda PCP '+ZBP->ZBP_NUM,,aOrdem)

TRCell():New(oSection1,"CODIGO"	         , ,'Ref.'	         , ,15  ,.F.,)
TRCell():New(oSection1,"DESCRICAO"	     , ,'Descriçao'	    	 , ,50  ,.F.,)
TRCell():New(oSection1,"QUANT"     	     , ,'Quantidade'         ,'@E 999,999.99' ,15  ,.F.,)
TRCell():New(oSection1,"SOLICITANTE"     , ,'Solicitante'   	 , ,20  ,.F.,)
TRCell():New(oSection1,"DATASOL"	     , ,'Data'	        	 , ,10  ,.F.,)
TRCell():New(oSection1,"PEDIDOS"	     , ,'Pedidos'	    	 , ,150  ,.F.,)


oSection1:SetLineBreak(.f.)		//Quebra de linha automatica
	
return(oReport)

Static Function ReportPrint(oReport)

Local oSection1	:= oReport:Section(1) 
Local nOrdem 	:= oSection1:GetOrder()
Local oBreak
Local aDados := {}

oSection1:Cell("CODIGO"      ):SetBlock( { || ZBP->ZBP_COD  }) 
oSection1:Cell("DESCRICAO"   ):SetBlock( { || ZBP->ZBP_DESCRI  }) 
oSection1:Cell("QUANT"       ):SetBlock( { || ZBP->ZBP_QTDSOL  }) 
oSection1:Cell("SOLICITANTE" ):SetBlock( { || ZBP->ZBP_USRSOL  }) 
oSection1:Cell("DATASOL"     ):SetBlock( { || Dtoc(ZBP->ZBP_DATA)  }) 
oSection1:Cell("PEDIDOS"     ):SetBlock( { || ZBP->ZBP_PEDS  }) 

oSection1:SetHeaderPage(.F.)
oReport:SetMeter(0)

oSection1:Init()

dbSelectArea('ZBP')
dbSetOrder(1)
dbSeek(xFilial('ZBP')+cNumZBP)

While ZBP->ZBP_FILIAL+ZBP->ZBP_NUM == xFilial('ZBP')+cNumZBP
	oSection1:PrintLine()
	oReport:IncMeter()
    ZBP->(dbSkip())
EndDo
/*
For i := 1 To Len(aItens)
	aDados := aItens[i]
	oSection1:PrintLine()
	oReport:IncMeter()
Next i 
*/

oSection1:Finish()

Return()

