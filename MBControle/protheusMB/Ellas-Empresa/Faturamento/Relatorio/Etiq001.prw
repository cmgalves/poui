#include "protheus.ch"
#include "topconn.ch"
#include "tbiconn.ch"
/*/{Protheus.doc} ETIQ001
IMPRESSAO DE ETIQUETAS DESTINATÁRIO
@author Obify
@since 20/05/2021
@version undefined
@param lAutomatic, logical, Caso seja chamado por rotina automatica
@see www.obify.com.br
/*/

User Function Etiq001()
	Local Arq  		:= CriaTrab(,.F.)+".TXT" //Nome do Arquivo a Gerar
	Local Path 		:= GetTempPath() + Arq //Local de Geração do Arquivo
	Local ENTER		:= Chr(13)+Chr(10)
	Local ni		:= 0
	Local xi		:= 0
	Private cPerg	:= PADR("ETIQ001",10) //Pergunta
	Private cIpImp	:= AllTrim(SuperGetMV("WMS_ETQ001",.F.,"LPT1")) //Define a porta padrão da impressora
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
	DbSelectArea("SF2")
    DbSetOrder(1)
	DbSeek(xFilial("SF2")+MV_PAR01+MV_PAR02)

	DbSelectArea("SD2")
    DbSetOrder(3)
	DbSeek(xFilial("SD2")+MV_PAR01+MV_PAR02)

	DbSelectArea("SC5")
    DbSetOrder(1)
	DbSeek(xFilial("SC5")+SD2->D2_PEDIDO)

    DbSelectArea("SA1")
    DbSetOrder(1)
    DbSeek(xFilial("SA1")+SF2->F2_CLIENTE+SF2->F2_LOJA)

	//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
	//³Começa LOOP de impressao³
	//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
	For xi:= 1 to Iif(MV_PAR03=0,1,MV_PAR03)
		ni++
		//cVar := " ^XA~TA000~JSN^LT0^MNW^MTT^PON^PMN^LH0,0^JMA^PR4,4~SD15^JUS^LRN^CI0^XZ"+ENTER
		If ni == 1
			cVar := " ^XA~TA000~JSN^LT0^MNW^MTT^PON^PMN^LH0,0^JMA^PR2,2~SD15^JUS^LRN^CI27^PA0,1,1,0^XZ"+ENTER
		Else
			cVar := ""
		EndIf

		cVar += " ^XA"+ENTER
		cVar += " ^MMT"+ENTER
		cVar += " ^PW871"+ENTER
		cVar += " ^LL535"+ENTER
		cVar += " ^LS0"+ENTER
		
		IF !Empty(SA1->A1_COMPENT)
			cVar += "^FT49,48^A0N,28,28^FH\^CI28^FDDestinatario:^FS^CI27"
			cVar += "^FT49,83^A0N,28,28^FH\^CI28^FD"+AllTrim(SA1->A1_NOME)+"^FS^CI27"
			cVar += "^FT49,162^A0N,28,28^FH\^CI28^FDPedido:"+TRANSFORM(SC5->C5_ZIDATS, "@E 9999999")+"^FS^CI27"
			cVar += "^FT49,197^A0N,28,28^FH\^CI28^FDNota Fiscal:"+SF2->F2_DOC+" - "+SF2->F2_SERIE+"^FS^CI27"
			cVar += "^FT49,232^A0N,28,28^FH\^CI28^FDTransportadora:"+Posicione("SA4",1,xFilial("SA4")+SF2->F2_TRANSP,"A4_NREDUZ")+"^FS^CI27"
			cVar += "^FT49,309^A0N,28,28^FH\^CI28^FD"+Alltrim(SA1->A1_END)+"^FS^CI27"
			cVar += "^FT49,344^A0N,28,28^FH\^CI28^FDComplem.:"+Alltrim(SA1->A1_COMPENT)+"^FS^CI27"
			cVar += "^FT49,379^A0N,28,28^FH\^CI28^FDBairro:"+Alltrim(SA1->A1_BAIRRO)+"^FS^CI27"
			cVar += "^FT49,414^A0N,28,28^FH\^CI28^FD"+Alltrim(SA1->A1_MUN)+" - "+SA1->A1_EST+"^FS^CI27"
			cVar += "^FT49,449^A0N,28,28^FH\^CI28^FDCEP:"+SA1->A1_CEP+"^FS^CI27"
		Else
			cVar += "^FT49,48^A0N,28,28^FH\^CI28^FDDestinatario:^FS^CI27"
			cVar += "^FT49,83^A0N,28,28^FH\^CI28^FD"+AllTrim(SA1->A1_NOME)+"^FS^CI27"
			cVar += "^FT49,162^A0N,28,28^FH\^CI28^FDPedido:"+TRANSFORM(SC5->C5_ZIDATS, "@E 9999999")+"^FS^CI27"
			cVar += "^FT49,197^A0N,28,28^FH\^CI28^FDNota Fiscal:"+SF2->F2_DOC+" - "+SF2->F2_SERIE+"^FS^CI27"
			cVar += "^FT49,232^A0N,28,28^FH\^CI28^FDTransportadora:"+Posicione("SA4",1,xFilial("SA4")+SF2->F2_TRANSP,"A4_NREDUZ")+"^FS^CI27"
			cVar += "^FT49,309^A0N,28,28^FH\^CI28^FD"+Alltrim(SA1->A1_END)+"^FS^CI27"
			cVar += "^FT49,344^A0N,28,28^FH\^CI28^FDBairro:"+Alltrim(SA1->A1_BAIRRO)+"^FS^CI27"
			cVar += "^FT49,379^A0N,28,28^FH\^CI28^FD"+Alltrim(SA1->A1_MUN)+" - "+SA1->A1_EST+"^FS^CI27"
			cVar += "^FT49,414^A0N,28,28^FH\^CI28^FDCEP:"+SA1->A1_CEP+"^FS^CI27"
		EndIf
		cVar += " ^PQ1,0,1,Y"+ENTER
		cVar += " ^XZ"+ENTER


		//Imprimi dados do Remetente

		cVar += " ^XA"+ENTER
		cVar += " ^MMT"+ENTER
		cVar += " ^PW871"+ENTER
		cVar += " ^LL535"+ENTER
		cVar += " ^LS0"+ENTER
		cVar += "^FT91,70^A0N,42,41^FH\^CI28^FDRemetente^FS^CI27"
		cVar += "^FT91,123^A0N,42,41^FH\^CI28^FDEllas Comércio de Utilidades^FS^CI27"
		cVar += "^FT91,176^A0N,42,41^FH\^CI28^FDDomésticas^FS^CI27"
		cVar += "^FT86,235^A0N,39,41^FH\^CI28^FDRodovia SP 95, Km 54,9, S/N^FS^CI27"
		cVar += "^FT86,284^A0N,39,41^FH\^CI28^FDCascalho^FS^CI27"
		cVar += "^FT86,333^A0N,39,41^FH\^CI28^FDPedreira-SP^FS^CI27"
		cVar += "^FT86,382^A0N,39,41^FH\^CI28^FDCEP:13920-000^FS^CI27"
		cVar += " ^PQ1,0,1,Y"+ENTER
		cVar += " ^XZ"+ENTER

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
