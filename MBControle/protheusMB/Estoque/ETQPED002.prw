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

User Function EtqPED02()
	Local Arq  		:= CriaTrab(,.F.)+".TXT" //Nome do Arquivo a Gerar
//	Local Path 		:= "C:\temp\"+Arq//\\GetTempPath() + Arq //Local de Geração do Arquivo
    //Local Path 		:= "\zebra\"+Arq//\\GetTempPath() + Arq //Local de Geração do Arquivo
	Local Path 		:= GetTempPath() + Arq //Local de Geração do Arquivo
    Local ENTER		:= Chr(13)+Chr(10)
	Local i         := 0
    Local ni		:= 0
	Local xi:=j:=y  := 0
    Local nLin      := 0
    Local nLinha    := 0
    Local nVol      := 0
    Local cPed      := ""
    Local aAdicional:= {}
    Local cProd     := ""
    Local nQtdEti   := 0
    Local cVar      := cVar2 := ""
    Local nVolAd    := 0
	Private cPerg	:= PADR("ETQPED02",10) //Pergunta
	Private cIpImp	:= AllTrim(SuperGetMV("WMS_ETQ001",.F.,"LPT1")) //Define a porta padrão da impressora
	Private nHdl

    //If ExistDir(Path)
	    nHdl    := fCreate(Path) //Cria Arquivo para gravação das etiquetas
    //Else
    //    MsgAlert("Crie o Diretorio  '" + Path +" na maquina!! ","Atenção")
    //    Return
    //EndIf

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
    cPed := MV_PAR01
    
    If !Empty(MV_PAR02) .and. Empty(MV_PAR03) //Se preencher o Produto, precisa preencher qtde de Etiquetas
        MsgAlert("O Produto foi informado, então informe a quantidade de etiqueta tambem!","Atenção")
        Return
    EndIf
    
    cProd := MV_PAR02
    nQtdEti := MV_PAR03


    cQuery:= " SELECT "

	DbSelectArea("SC5")
    DbSetOrder(1)
	DbSeek(xFilial("SC5")+cPed)

    DbSelectArea("SA1")
    DbSetOrder(1)
    DbSeek(xFilial("SA1")+SC5->C5_CLIENT+SC5->C5_LOJACLI)
    cString := SA1->A1_NOME
    
    DbSelectArea("SC6")
    DbSetOrder(1)
	DbSeek(xFilial("SC6")+SC5->C5_NUM)
   
    While !SC6->(Eof()) .and. SC6->C6_FILIAL+SC6->C6_NUM == xFilial("SC6")+cPed

        //ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
        //³Começa LOOP de impressao³
        //ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
        nVol := 0

        IF !Empty(cProd)
            If SC6->C6_PRODUTO <> cProd    
                SC6->(DbSkip())
                Loop
            EndIf
        EndIf
        DbSelectArea("SB1")
        DbSetOrder(1)
	    DbSeek(xFilial("SB1")+SC6->C6_PRODUTO)
        //Procurando pelo nome Atilio
        If !Empty(SB1->B1_ZZADD) //TRATA O ADICIONAL PARA SAIR ETIQUETA TBM
            nPos := aScan(aAdicional, {|x| AllTrim(x[1]) == Alltrim(SB1->B1_ZZADD)})
            If nPos <= 0
                aadd(aAdicional,{SB1->B1_ZZADD,SC6->C6_QTDVEN,SB1->B1_CONV})
            EndIf
        EndIf

        If SB1->B1_CONV <> 0
            nVol := SC6->C6_QTDVEN / SB1->B1_CONV
        Else
            nVol := 1
        EndIf

        //Travei com 2 volumes para testar a impressao e não gastar muita etiqueta
        //nVol := 2 
        For xi:= 1 to Iif(!Empty(cProd),nQtdEti,nVol) 
            ni++

            If ni == 1
                cVar := "^XA~TA000~JSN^LT0^MNW^MTT^PON^PMN^LH0,0^JMA^PR6,6~SD15^JUS^LRN^CI27^PA0,1,1,0^XZ"+ENTER
            Else
                cVar := ""
            EndIf

            cVar += "^XA"+ENTER
            cVar += "^MMT"+ENTER
            cVar += "^PW815"+ENTER
            cVar += "^LL488"+ENTER
            cVar += "^LS0"+ENTER
            nLin := mlcount(cString,29)
            nLinha := 145
            cVar += "^FO12,5^GB799,475,3^FS"+ENTER
            cVar += "^FT18,71^A0N,45,46^FH\^CI28^FDPEDIDO:"+SC5->C5_NUM+"^FS^CI27"+ENTER
            For i := 1 to nLin
                cVar += "^FT18,"+Str(nLinha)+"^A0N,45,46^FH\^CI28^FD"+memoline(cString,29,i,,.t.)+"^FS^CI27"+ENTER
                nLinha += 56
            Next
            //^FT18,145^A0N,45,46^FH\^CI28^FDCliente: 123456789012345678901234567^FS^CI27
            //^FT18,201^A0N,45,46^FH\^CI28^FD12345678901234567890123456789012345^FS^CI27
            cVar += "^FO18,229^GB793,0,3^FS"+ENTER
            cVar += "^FT15,274^A0N,37,35^FH\^CI28^FDProduto: "+Alltrim(SB1->B1_COD)+" - "+Substr(SB1->B1_DESC,1,26)+"^FS^CI27"+ENTER
            cVar += "^FT15,320^A0N,37,35^FH\^CI28^FD"+Substr(SB1->B1_DESC,27,26)+"^FS^CI27"+ENTER
            If SB1->B1_TIPO == 'PA'
                cVar += "^FT514,354^A0N,23,23^FH\^CI28^FDDUN14^FS^CI27"+ENTER
                cVar += "^BY2,3,87^FT437,448^BCN,,Y,N"+ENTER
                cVar += "^FH\^FD>;"+Alltrim(SB1->B1_ZZDUN14)+"^FS"+ENTER
            EndIf
            //cVar += ^FH\^FD>;17897698200085^FS
            cVar += "^FT647,59^A0N,23,23^FH\^CI28^FDPLASTICOS MB^FS^CI27"+ENTER
            cVar += "^FO634,8^GB0,82,3^FS"+ENTER
            cVar += "^FO10,88^GB796,0,3^FS"+ENTER
            If SB1->B1_TIPO == 'PA'
                cVar += "^FT125,470^BQN,2,5"+ENTER
                cVar += "^FH\^FDLA,"+Alltrim(SB1->B1_ZZDUN14)+"^FS"+ENTER
                //cVar += "^FH\^FDLA,17897698200085^FS"
                cVar += "^FT33,409^A0N,23,23^FH\^CI28^FDDUN14^FS^CI27"+ENTER
            EndIf
            cVar += "^FT586,77^A0N,23,30^FH\^CI28^FD"+CVALTOCHAR(ni)+"^FS^CI27
            cVar += "^PQ1,0,1,Y"+ENTER
            cVar += "^XZ"+ENTER

            If fWrite(nHdl,cVar,Len(cVar)) != Len(cVar) //Gravacao do arquivo
                If !MsgAlert("Ocorreu um erro na gravacao do arquivo !!","Atencao!")
                    fClose(nHdl)
                    Return
                Endif
            Endif
        Next
    SC6->(DbSkip())
    EndDo
    
    If Len(aAdicional)>0
        For j:=1 To Len(aAdicional)
            y := 0
            nVolAd := 0
            DbSelectArea("SB1")
            DbSetOrder(1)
	        DbSeek(xFilial("SB1")+aAdicional[j][1])
            nVolAd  := aAdicional[j][2] / aAdicional[j][3]
            For y:=1 to nVolAd
                cVar2 := ""
                cVar2 += "^XA"+ENTER
                cVar2 += "^MMT"+ENTER
                cVar2 += "^PW815"+ENTER
                cVar2 += "^LL488"+ENTER
                cVar2 += "^LS0"+ENTER
  
                nLin := mlcount(cString,29)
                nLinha := 145
                cVar2 += "^FO12,5^GB799,475,3^FS"+ENTER
                cVar2 += "^FT18,71^A0N,45,46^FH\^CI28^FDPEDIDO:"+cPed+"^FS^CI27"+ENTER
                For i := 1 to nLin
                    cVar2 += "^FT18,"+Str(nLinha)+"^A0N,45,46^FH\^CI28^FD"+memoline(cString,29,i,,.t.)+"^FS^CI27"+ENTER
                    nLinha += 56
                Next
                //^FT18,145^A0N,45,46^FH\^CI28^FDCliente: 123456789012345678901234567^FS^CI27
                //^FT18,201^A0N,45,46^FH\^CI28^FD12345678901234567890123456789012345^FS^CI27
                cVar2 += "^FO18,229^GB793,0,3^FS"+ENTER
                cVar2 += "^FT15,274^A0N,37,35^FH\^CI28^FDProduto: "+Alltrim(SB1->B1_COD)+" - "+Substr(SB1->B1_DESC,1,26)+"^FS^CI27"+ENTER
                cVar2 += "^FT15,320^A0N,37,35^FH\^CI28^FD"+Substr(SB1->B1_DESC,27,26)+"^FS^CI27"+ENTER
                If SB1->B1_TIPO == 'PA'
                    cVar2 += "^FT514,354^A0N,23,23^FH\^CI28^FDDUN14^FS^CI27"+ENTER
                    cVar2 += "^BY2,3,87^FT437,448^BCN,,Y,N"+ENTER
                    cVar2 += "^FH\^FD>;"+Alltrim(SB1->B1_ZZDUN14)+"^FS"+ENTER
                EndIf
                //cVar += ^FH\^FD>;17897698200085^FS
                cVar2 += "^FT647,59^A0N,23,23^FH\^CI28^FDPLASTICOS MB^FS^CI27"+ENTER
                cVar2 += "^FO634,8^GB0,82,3^FS"+ENTER
                cVar2 += "^FO10,88^GB796,0,3^FS"+ENTER
                If SB1->B1_TIPO == 'PA'
                    cVar2 += "^FT125,470^BQN,2,5"+ENTER
                    cVar2 += "^FH\^FDLA,"+Alltrim(SB1->B1_ZZDUN14)+"^FS"+ENTER
                    //cVar += "^FH\^FDLA,17897698200085^FS"
                    cVar2 += "^FT33,409^A0N,23,23^FH\^CI28^FDDUN14^FS^CI27"+ENTER
                EndIf
                cVar2 += "^PQ1,0,1,Y"+ENTER
                cVar2 += "^XZ"+ENTER

                If fWrite(nHdl,cVar2,Len(cVar2)) != Len(cVar2) //Gravacao do arquivo
                    If !MsgAlert("Ocorreu um erro na gravacao do arquivo !!","Atencao!")
                        fClose(nHdl)
                        Return
                    Endif
                Endif
            Next y
        Next j
    EndIf

	fClose(nHdl)

	//Mapeia a porta de impressao no cliente
	WaitRun('CMD /C NET USE LPT3 /DELETE')
	WaitRun('CMD /C NET USE LPT3 '+cIpImp) //  \\192.168.0.15\ZEBRA_ZT240 (Exemplo)
    
    // Copia arquivos do servidor para o remote local, sem compactar antes de transmitir
    //CpyS2T( Path, "C:\TEMP", .F. )
    //PathLoc := "C:\TEMP\"+Arq
    //cRet := CpyF2Web(Path, .f., .F., .f.,.f.)
	WaitRun('CMD /C COPY "'+Path+'" LPT3')
    //WaitRun('CMD /C COPY "'+PathLoc+'" LPT3')
    //WaitRun('CMD /C COPY "C:\TEMP\"'+Arq+'" LPT3')

	WaitRun('CMD /C NET USE LPT3 /DELETE')

	MsgAlert("Arquivo  '" + Path + "'  Gerado com Sucesso e Enviado para Impressora '"+cIpImp+"'!","Atenção")	

	//fErase(Path)
Return
