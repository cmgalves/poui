#include "protheus.ch"
#include "topconn.ch"
#include "tbiconn.ch"
/*/{Protheus.doc} ETIQPI
IMPRESSAO DE ETIQUETAS DESTINATÁRIO
@author Obify
@since 20/05/2021
@version undefined
@param lAutomatic, logical, Caso seja chamado por rotina automatica
@see www.obify.com.br
/*/

User Function ETQPI001()
	Local Arq  		:= CriaTrab(,.F.)+".TXT" //Nome do Arquivo a Gerar
	Local Path 		:= GetTempPath() + Arq //Local de Geração do Arquivo
	Local ENTER		:= Chr(13)+Chr(10)
	Local i         := 0
    Local ni		:= 0
	Local xi		:= 0
    Local nLin      := 0
    Local nLinha    := 0
	Private cPerg	:= PADR("ETQPI001",10) //Pergunta
	Private cIpImp	:= AllTrim(SuperGetMV("WMS_ETQPI",.F.,"LPT1")) //Define a porta padrão da impressora
	Private nHdl
	nHdl    := fCreate(Path) //Cria Arquivo para gravação das etiquetas

    If !Pergunte(cPerg,.T.)
		Return
	EndIf
	
	//Verifica se a rotina é automatica
    /*
    If !Empty(cProd)
		Pergunte(cPerg,.F.)
		mv_par01 := cProd
		//mv_par02 := cProd
		mv_par02 := nQtde		
		mv_par03 := cLote 
	Else
		If !Pergunte(cPerg,.T.)
			Return
		EndIf
	EndIf
    */
	DbSelectArea("SC2")
    DbSetOrder(1)
	DbSeek(xFilial("SC2")+MV_PAR01)

   	DbSelectArea("SB1")
    DbSetOrder(1)
	DbSeek(xFilial("SB1")+SC2->C2_PRODUTO)
	//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
	//³Começa LOOP de impressao³
	//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
	For xi:= 1 to Iif(MV_PAR02=0,1,MV_PAR02)
		//nVolume := Iif(MV_PAR03=0,0,MV_PAR03)
		ni++
		//cVar := " ^XA~TA000~JSN^LT0^MNW^MTT^PON^PMN^LH0,0^JMA^PR4,4~SD15^JUS^LRN^CI0^XZ"+ENTER
		If ni == 1
			cVar := "<xpml><page quantity='0' pitch='61.1 mm'></xpml>I8,1,001"+ENTER
			cVar += "ZN"+ENTER
			cVar += "q811"+ENTER
			cVar += "S20"+ENTER
			cVar += "OD"+ENTER
			cVar += "*D5F"+ENTER
			cVar += "JF"+ENTER
			cVar += "H20"+ENTER
			cVar += "ZT"+ENTER
			cVar += "Q488,25"+ENTER
			cVar += "<xpml></page></xpml><xpml><page quantity='1' pitch='61.1 mm'></xpml>N"+ENTER			
		Else
			cVar := ""
		EndIf

		cQrCode := SC2->C2_PRODUTO//SC2->C2_NUM+SC2->C2_ITEM+SC2->C2_SEQUEN

		cVar += 'X13,12,3,798,477'+ENTER
		cVar += 'b665,358,QR,0,0,o2,r5,m4,g0,s8,"'+cQrCode+'"'+ENTER
		cVar += 'T645,464,2,8,34,34,N,"OP:'+Alltrim(SC2->C2_NUM+SC2->C2_ITEM+SC2->C2_SEQUEN)+'"'+ENTER
		cVar += 'T640,398,2,8,34,34,N,"Qtde.:  '+Transform(SC2->C2_QUANT, "@E 999,999.99")+'"'+ENTER
		cVar += 'LO14,336,781,3'+ENTER
		cVar += 'LO271,259,3,3'+ENTER
		cVar += 'T356,398,2,8,34,34,N,"Prod.:  ____/_____/_______"'+ENTER
		cVar += 'T357,460,2,8,28,28,N,"Emissao:'+DTOC(SC2->C2_EMISSAO)+'"'+ENTER
		cVar += 'T768,328,2,8,62,62,N,"Produto:'+SC2->C2_PRODUTO+'"'+ENTER
		cVar += 'T768,246,2,8,51,51,N,"'+Substr(SB1->B1_DESC,1,25)+'"'+ENTER
		cVar += 'T768,178,2,8,51,51,N,"'+Substr(SB1->B1_DESC,26,40)+'"'+ENTER
		cVar += 'T768,87,2,8,45,45,N,"Quantidade:________________"'+ENTER
		cVar += 'W1'+ENTER
		cVar += '<xpml></page></xpml><xpml><end/></xpml>'+ENTER
  
	   	If fWrite(nHdl,cVar,Len(cVar)) != Len(cVar) //Gravacao do arquivo
			If !MsgAlert("Ocorreu um erro na gravacao do arquivo !!","Atencao!")
				fClose(nHdl)
				Return
			Endif
		Endif
	Next
	fClose(nHdl)

	//Mapeia a porta de impressao no cliente
	WaitRun('CMD /C NET USE LPT3 /DELETE')
	WaitRun('CMD /C NET USE LPT3 '+cIpImp) //  \\192.168.0.15\ZEBRA_ZT240 (Exemplo)

	WaitRun('CMD /C COPY "'+Path+'" LPT3')

	WaitRun('CMD /C NET USE LPT3 /DELETE')

	MsgAlert("Arquivo  '" + Path + "'  Gerado com Sucesso e Enviado para Impressora '"+cIpImp+"'!","Atenção")	

	fErase(Path)
Return
