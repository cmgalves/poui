#INCLUDE "PROTHEUS.CH"
#DEFINE STR0001 "Apura็ใo do Banco de Horas"
#DEFINE STR0002 'Este programa tem como objetivo calcular o banco de horas'
#DEFINE STR0003 'semanalmente.                                            '
#DEFINE STR0004 "Atencao"
#DEFINE STR0005 "Codigo de evento de ajuste nใo ้ vแlido. Verifique se estแ cadastrado e se o tipo ้ de Desconto."
#DEFINE STR0006 "OK"
#DEFINE STR0007 "Evento incorreto"
#DEFINE STR0008 "Compensa็ใo do Banco de Horas"
#DEFINE STR0009 'Este programa tem como objetivo compensar o banco de horas'
#DEFINE STR0010 'pelos eventos de descanso.                                '
/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
ฑฑฺฤฤฤฤฤฤฤฤฤฤยฤฤฤฤฤฤฤฤฤฤยฤฤฤฤฤฤฤยฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤยฤฤฤฤฤฤยฤฤฤฤฤฤฤฤฤฤฟฑฑ
ฑฑณFuno    ณ COMPBH  ณ Autor ณ RICARDO DUARTE         ณ Data ณ 23/12/22 ณฑฑ
ฑฑรฤฤฤฤฤฤฤฤฤฤลฤฤฤฤฤฤฤฤฤฤมฤฤฤฤฤฤฤมฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤมฤฤฤฤฤฤมฤฤฤฤฤฤฤฤฤฤดฑฑ
ฑฑณDescrio ณ Compensacao de Banco de Horas Diแrio                       ณฑฑ
ฑฑรฤฤฤฤฤฤฤฤฤฤลฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤดฑฑ
ฑฑณ Uso  	 ณ SIGAPON				             						  ณฑฑ
ฑฑรฤฤฤฤฤฤฤฤฤฤมฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤดฑฑ
ฑฑณ         ATUALIZACOES SOFRIDAS DESDE A CONSTRU€AO INICIAL.             ณฑฑ
ฑฑรฤฤฤฤฤฤฤฤฤฤฤฤยฤฤฤฤฤฤฤฤยฤฤฤฤฤฤยฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤดฑฑ
ฑฑณProgramador ณ Data   ณ BOPS ณ  Motivo da Alteracao                     ณฑฑ
ฑฑรฤฤฤฤฤฤฤฤฤฤฤฤลฤฤฤฤฤฤฤฤลฤฤฤฤฤฤลฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤดฑฑ
ฑฑณ            ณ12/12/08ณ------ณSeparacao de rotinas e ajustes diversos.  ณฑฑ
ฑฑรฤฤฤฤฤฤฤฤฤฤฤฤลฤฤฤฤฤฤฤฤลฤฤฤฤฤฤลฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤดฑฑ
ฑฑณ            ณ03/09/09ณ------ณValorizacao Saldo Evento no SPI           ณฑฑ
ฑฑภฤฤฤฤฤฤฤฤฤฤฤฤมฤฤฤฤฤฤฤฤมฤฤฤฤฤฤมฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤูฑฑ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿*/

/*

OBSERVACOES
===========
1) Compensacao do Banco de Horas
- A cada debito no banco, precisamos identificar a hora que foi baixada.
Estou pensando em  criar um campo no SPI (data de descanso e residuo).
A cada descanso, deve-se preencher estes dois campos.

PREMISSAS
=========

Compensacao do banco de horas
-----------------------------
	1) Ler todos os eventos de desconto que estiverem no banco sem o Status de Baixado e sem data de compensacao
	2) Eventos de desconto que nao foram compensados completamente terao a data de compensacao em branco e um saldo
	de residuo a compensar em outra oportunidade.
	3) Eventos de provento que nao foram compensados completamente tera a data de compensacao preenchida porem com
	um saldo de residuo a compensar em outra oportunidade, quando compensar o restante do saldo esta data de sera 
	alterada para a ultima data utilizada na compensacao.
	4) Podemos colocar um campo de observacao indicando todas as datas dos eventos de desconto utilizados para 
	compensar um evento de provento. (Data / Codigo / Quantidade)
*/

User Function COMPBH()

Local aArea			:= GetArea()
Local aAreaSPI		:= SPI->( GetArea() )
Local aAreaSRA		:= SRA->( GetArea() )
Local aAreaSPB		:= SPB->( GetArea() )
Local aSays 		:= {}
Local aButtons		:= {}
Local cPerg			:= ""
Local nOpcA			:= 0.00

Private lAbortPrint := .F.
Private cCadastro   := OemToAnsi( STR0008 )

cPerg			:= "COMPBH    "

fPerg(cPerg)
Pergunte(cPerg,.F.)

aAdd(aSays,OemToAnsi( STR0009 ) )
aAdd(aSays,OemToAnsi( STR0010 ) )

aAdd(aButtons, { 5,.T.,{|| Pergunte(cPerg,.T.) } } )
aAdd(aButtons, { 1,.T.,{|o| nOpcA := 1,IF(gpconfOK(),FechaBatch(),nOpcA:=0 ) }} )
aAdd(aButtons, { 2,.T.,{|o| FechaBatch() }} )

FormBatch( cCadastro, aSays, aButtons )
	
IF ( nOpcA == 1 )
	Processa(  {|| U_ApurBhProc() } , STR0008 , NIL , .T. )
EndIF

RestArea( aAreaSPI )
RestArea( aAreaSPB )
RestArea( aAreaSRA )
RestArea( aArea )

Return( NIL )

/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
ฑฑษออออออออออัอออออออออออหอออออออัออออออออออออออออออออหออออออัอออออออออออออปฑฑ
ฑฑบPrograma  ณAPURABHPROCบAutor  ณ                    บ Data ณ  18/09/05   บฑฑ
ฑฑฬออออออออออุอออออออออออสอออออออฯออออออออออออออออออออสออออออฯอออออออออออออนฑฑ
ฑฑบDesc.     ณ Processamento do calculo do banco de horas.                 บฑฑ
ฑฑฬออออออออออุอออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออนฑฑ
ฑฑบUso       ณ Ponto Eletronico                                            บฑฑ
ฑฑศออออออออออฯอออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออผฑฑ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿*/
User Function ApurBhProc()

Local nx
Local nPosProv 		:= 0
Local nQtdeDesc		:= 0
Local nQtdeSld		:= 0
Local dDtComp		:= ctod("")
Local dDtDesc		:= ctod("")
Local cPdProv		:= "999"
Local cPdDesc		:= "998"

Private aProv		:= {}
Private aDesc		:= {}

//-- Variaveis dos parametros selecionados pelo usuario
cFilDe		:= mv_par01		// Filial De
cFilAte		:= mv_par02		// Filial At้
cTurnoDe	:= mv_par03		// Turno De
cTurnoAte	:= mv_par04		// Turno At้
cMatDe		:= mv_par05		// Matricula De
cMatAte		:= mv_par06		// Matricula At้
cRegraDe	:= mv_par07		// Regra Apontam. De
cRegraAte	:= mv_par08		// Regra Apontam. Ate
cSituacao	:= mv_par09		// Situa็๕es
cCategoria	:= mv_par10		// Categorias a gerar
cSindDe		:= mv_par11		// Sindicato De
cSindAte	:= mv_par12		// Sindicato Ate
nTipoProc	:= mv_par13		// Tipo de Processamento: 1-Compensacao / 2-Limpeza
dDataIni	:= mv_par14		// Data Inicial de Processamento
dDataFim	:= mv_par15		// Data Final de Processamento


//-- Processamento das compensacoes do Banco de Horas
Dbselectarea("SPI")
DbSetOrder(2)

dbSelectArea("SRA")
dbSetorder(1)
dbseek(cFilDe+cMatDe,.T.)
ProcRegua( SRA->( reccount() ) )

//Limpa os residuos
If nTipoProc == 2
	fLimpaComp()
Endif

//Processa a compensacao
If nTipoProc == 1
	While ! SRA->( EOF() ) .And. SRA->RA_FILIAL + SRA->RA_MAT <= cFilAte + cMatAte
		IncProc()
		
		//-- Consiste intervalo de parametrizacao
		If	( SRA->RA_FILIAL < cFilDe .Or. SRA->RA_FILIAL > cFilAte ) .Or. ;
			( SRA->RA_TNOTRAB < cTurnoDe .Or. SRA->RA_TNOTRAB > cTurnoAte ) .Or. ;
			( SRA->RA_MAT < cMatDe .Or. SRA->RA_MAT > cMatAte ) .Or. ;
			( SRA->RA_REGRA < cRegraDe .Or. SRA->RA_REGRA > cRegraAte ) .Or. ;
			( !(SRA->RA_SITFOLH $cSituacao) .Or. !(SRA->RA_CATFUNC $cCategoria) ) .Or. ;
			( SRA->RA_SINDICA < cSindDe .Or. SRA->RA_SINDICA > cSindAte )
			SRA->( dbskip() )
			loop
		Endif

		//Zera Array
		aProv		:= {}
		aDesc		:= {}
		

		SPI->( dbseek(SRA->RA_FILIAL + SRA->RA_MAT + dtos(dDataIni),.T.) )
		//-- Acumulo em array todos os proventos e descontos que ainda nใo foram processados
		While ! SPI->( EOF() ) .And. SRA->RA_FILIAL + SRA->RA_MAT == SPI->PI_FILIAL + SPI->PI_MAT
			If !( Dtos(SPI->PI_DATA) < Dtos(dDataIni) .Or. Dtos(SPI->PI_DATA) > Dtos(dDataFim) )
				If ( (EMPTY(SPI->PI_DTCOMP) .Or. SPI->PI_SLDCOMP > 0.00) .And. EMPTY(SPI->PI_DTBAIX) .And. EMPTY(SPI->PI_STATUS) )
					If PosSP9(SPI->PI_PD,SRA->RA_FILIAL,"P9_TIPOCOD") $"1*3"
						Aadd(aProv,{ SPI->(recno()),SPI->PI_DATA,SPI->PI_QUANT,SPI->PI_SLDCOMP,0.00,CTOD("")})
					ElseIf PosSP9(SPI->PI_PD,SRA->RA_FILIAL,"P9_TIPOCOD") == "2"
						Aadd(aDesc,{ SPI->(recno()),SPI->PI_DATA,SPI->PI_QUANT,SPI->PI_SLDCOMP,0.00,CTOD("")})
					Endif
				Endif
			Endif
			SPI->( dbskip() )
		Enddo
		
		//-- Processo o calculo das horas compensadas
		nPosProv	:= 0
		nQtdeDesc	:= 0
		nQtdeSld	:= 0
		dDtComp		:= ctod("")
		dDtDesc		:= ctod("")
			
		For nx := 1 to len(aDesc)
			//-- Varivaeis com as informaoes do evento de desconto
			dDtDesc		:= aDesc[nx,2]
			nQtdeDesc	:= aDesc[nx,3]
			nQtdeSld	:= aDesc[nx,4]

			//-- Verifica os proventos utilizados a partir da quantidade do desconto corrente.
			lRetProv	:= VERPROV(@dDtDesc,@nQtdeDesc,@nQtdeSld,@dDtComp,@nPosProv)
			
			//-- Interrompe o processamento do funcionario corrente pois chegou ao final dos proventos.
			If !lRetProv
				exit
			Else
				//-- Retornou e conseguiu abater integralmente o desconto
				If nQtdeSld == 0
					aDesc[nx,6]	:= dDtComp
					aDesc[nx,4]	:= 0
				Else
				//-- Retornou com uma quantidade de saldo de descontos
					aDesc[nx,6]	:= dDtComp
					aDesc[nx,4]	:= nQtdeSld
					exit
				Endif
			Endif
		next nx
		
		//-- Atualiza os registro de banco de horas para proventos
		For nx := 1 to len(aProv)
			SPI->( dbgoto(aProv[nx,1]) )
			RecLock("SPI",.F.)
			SPI->PI_DTCOMP	:= aProv[nx,6]
			SPI->PI_SLDCOMP	:= aProv[nx,4]
			//-- Baixar o evento imediatamente quando o saldo a compensar do pr๓prio evento foi igual a zero
//			If SPI->PI_SLDCOMP == 0 .And. !Empty(aProv[nx,6])
			If !Empty(aProv[nx,6])
				SPI->PI_DTBAIX := dDataBase
				SPI->PI_STATUS := 'B'
			Endif
			SPI->(MsUnlock())

			//-- Gravar evento saldo a compensar.
			If !Empty(aProv[nx,6]) .And. aProv[nx,4] > 0
				cCodEveAtu	:= SPI->PI_PD
				cDatEveAtu	:= SPI->PI_DATA
				cCCtEveAtu	:= SPI->PI_CC
				//-- Encontrar o % de banco de horas
				nPercBH		:= PosSP9( cCodEveAtu , xFilial("SPI",SRA->RA_FILIAL) , "P9_BHPERC"	, 1 , .F. )
				//-- Se estiver zerado aplica o % padrใo de 100
				IF nPercBH == 0
					nPercBH	:= 100
				Endif
				//-- Transforma em % de fato
				nPercBH		:= nPercBH / 100

				RecLock("SPI",.T.)
				SPI->PI_FILIAL	:= SRA->RA_FILIAL
				SPI->PI_MAT		:= SRA->RA_MAT
				SPI->PI_PD		:= cPdProv		//-- Eventos fixo de saldo a compensar 
				SPI->PI_CC		:= cCCtEveAtu
				SPI->PI_DATA	:= cDatEveAtu
				SPI->PI_QUANT	:= aProv[nx,4]
				SPI->PI_QUANTV	:= fConvHr( fConvHr( aProv[nx,4] , "D" ) * nPercBH , "H" )
				SPI->PI_FLAG	:= "G"
				SPI->(MsUnlock())
			Endif

		next nx
		
		//-- Atualiza os registro de banco de horas para descontos
		For nx := 1 to Len(aDesc)
			SPI->( dbgoto(aDesc[nx,1]) )
			RecLock("SPI",.F.)
			SPI->PI_DTCOMP	:= aDesc[nx,6]
			SPI->PI_SLDCOMP	:= aDesc[nx,4]
			//-- Baixar o evento imediatamente quando o saldo a compensar do pr๓prio evento foi igual a zero
//			If SPI->PI_SLDCOMP == 0 .And. !Empty(aDesc[nx,6])
			If !Empty(aDesc[nx,6])
				SPI->PI_DTBAIX := dDataBase
				SPI->PI_STATUS := 'B'
			Endif
			SPI->(MsUnlock())

			//-- Gravar evento saldo a compensar.
			If !Empty(aDesc[nx,6]) .And. aDesc[nx,4] > 0
				cCodEveAtu	:= SPI->PI_PD
				cDatEveAtu	:= SPI->PI_DATA
				cCCtEveAtu	:= SPI->PI_CC
				//-- Encontrar o % de banco de horas
				nPercBH		:= PosSP9( cCodEveAtu , xFilial("SPI",SRA->RA_FILIAL) , "P9_BHPERC"	, 1 , .F. )
				//-- Se estiver zerado aplica o % padrใo de 100
				IF nPercBH == 0
					nPercBH	:= 100
				Endif
				//-- Transforma em % de fato
				nPercBH		:= nPercBH / 100

				RecLock("SPI",.T.)
				SPI->PI_FILIAL	:= SRA->RA_FILIAL
				SPI->PI_MAT		:= SRA->RA_MAT
				SPI->PI_PD		:= cPdDesc		//-- Eventos fixo de saldo a compensar 
				SPI->PI_CC		:= cCCtEveAtu
				SPI->PI_DATA	:= cDatEveAtu
				SPI->PI_QUANT	:= aDesc[nx,4]
				SPI->PI_QUANTV	:= fConvHr( fConvHr( aDesc[nx,4] , "D" ) * nPercBH , "H" )
				SPI->PI_FLAG	:= "G"
				SPI->(MsUnlock())
			Endif

		next nx
		
		SRA->( dbskip() )
	Enddo
Endif

Return( NIL )

/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
ฑฑษออออออออออัอออออออออออหอออออออัออออออออออออออออออออหออออออัอออออออออออออปฑฑ
ฑฑบPrograma  ณ VERPROV   บAutor  ณ                    บ Data ณ  06/10/05   บฑฑ
ฑฑฬออออออออออุอออออออออออสอออออออฯออออออออออออออออออออสออออออฯอออออออออออออนฑฑ
ฑฑบDesc.     ณ Abate os descontos nos proventos.                           บฑฑ
ฑฑฬออออออออออุอออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออนฑฑ
ฑฑบUso       ณ Ponto Eletronico                                            บฑฑ
ฑฑศออออออออออฯอออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออผฑฑ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿*/
Static Function VERPROV(dDtDesc,nQtdeDesc,nQtdeSld,dDtComp,nPosProv)
// data desconto - quantidade desconto - saldo a descontar

Local ny
Local lRet	:= .T.
nPosProv	:= If( nPosProv == 0 , 1 , nPosProv )
dDtComp		:= ctod("")

//-- Ajusta o saldo de descontos
nQtdeSld	:= If(nQtdeSld > 0,nQtdeSld,nQtdeDesc)
nQtdeDesc	:= 0

If !( lRet := nPosProv <= len(aProv) )
	return(lRet)
Endif

For ny := nPosProv to Len(aProv)
	// Se tem algum saldo de horas a baixar utilizo o saldo de horas
	If aProv[ny,4] > 0
		//-- Se a quantidade de proventos e menor ou igual a quantidade de descontos
		//-- Atualizo a data de compensacao nos proventos, zero o saldo a compensar de proventos e
		//-- diminuo o saldo de de descontos a compensar.
		If aProv[ny,4] <= nQtdeSld
			nQtdeSld	:= SubHoras( nQtdeSld , aProv[ny,4] )
			aProv[ny,4]	:= 0
			aProv[ny,6]	:= dDtDesc
			dDtComp		:= aProv[ny,2]
			//-- Se terminou o saldo de descontos retorno para buscar mais descontos.
			If nQtdeSld == 0
				exit
			Endif			
		Else
		//-- Se a quantidade de proventos e maior que a quantidade de descontos
		//-- Atualizo a data de compensacao nos proventos, diminuo o saldo de proventos a compensar
		//-- zero o saldo de de descontos a compensar.
			aProv[ny,4]	:= SubHoras( aProv[ny,4] , nQtdeSld )
			nQtdeSld	:= 0
			aProv[ny,6]	:= dDtDesc
			dDtComp		:= aProv[ny,2]
			//-- Se terminou o saldo de descontos retorno para buscar mais descontos.
			If nQtdeSld == 0
				exit
			Endif			
		Endif
	//-- Se nao tem saldo de horas utilizo a quantidade integral do evento de provento para compensar o saldo.
	ElseIf aProv[ny,3] > 0 .And. Empty(aProv[ny,6])
		//-- Se a quantidade de proventos e menor ou igual a quantidade de descontos
		//-- Atualizo a data de compensacao nos proventos, zero o saldo a compensar de proventos e
		//-- diminuo o saldo de de descontos a compensar.
		If aProv[ny,3] <= nQtdeSld
			nQtdeSld	:= SubHoras( nQtdeSld , aProv[ny,3] )
			aProv[ny,6]	:= dDtDesc
			dDtComp		:= aProv[ny,2]
			//-- Se terminou o saldo de descontos retorno para buscar mais descontos.
			If nQtdeSld == 0
				exit
			Endif			
		Else
		//-- Se a quantidade de proventos e maior que a quantidade de descontos
		//-- Atualizo a data de compensacao nos proventos, diminuo o saldo de proventos a compensar
		//-- zero o saldo de de descontos a compensar.
			aProv[ny,4]	:= SubHoras( aProv[ny,3] , nQtdeSld )
			nQtdeSld	:= 0
			aProv[ny,6]	:= dDtDesc
			dDtComp		:= aProv[ny,2]
			//-- Se terminou o saldo de descontos retorno para buscar mais descontos.
			If nQtdeSld == 0
				exit
			Endif			
		Endif
	Endif
next ny

nPosProv := ny

Return( lRet )

/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
ฑฑษออออออออออัอออออออออออหอออออออัออออออออออออออออออออหออออออัอออออออออออออปฑฑ
ฑฑบPrograma  ณ FPERG     บAutor  ณ                    บ Data ณ  18/09/05   บฑฑ
ฑฑฬออออออออออุอออออออออออสอออออออฯออออออออออออออออออออสออออออฯอออออออออออออนฑฑ
ฑฑบDesc.     ณ Cria as perguntas no SX1 do usuario.                        บฑฑ
ฑฑฬออออออออออุอออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออนฑฑ
ฑฑบUso       ณ Ponto Eletronico                                            บฑฑ
ฑฑศออออออออออฯอออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออผฑฑ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿*/
Static Function fPerg(cPerg)

Local aRegs := {}
Local i		:= 0
Local j		:= 0
cPerg := Padr(cPerg,Len(SX1->X1_GRUPO))

Aadd( aRegs,{ cPerg, "01","Filial De ?","ฟDe Sucursal ?","From Branch ?","mv_ch1","C",2,0,0,"G","naovazio","mv_par01","","","","","","","","","","","","","","","","","","","","","","","","","XM0","S","","",""} )
Aadd( aRegs,{ cPerg, "02","Filial At้ ?","ฟA Sucursal ?","To Branch ?","mv_ch2","C",2,0,0,"G","naovazio","mv_par02","","","","ZZ","","","","","","","","","","","","","","","","","","","","","XM0","S","","",""} )
Aadd( aRegs,{ cPerg, "03","Turno De ?","ฟDe Turno ?","From Shift ?","mv_ch3","C",3,0,0,"G","","mv_par03","","","","","","","","","","","","","","","","","","","","","","","","","SR6","S","","",""} )
Aadd( aRegs,{ cPerg, "04","Turno At้ ?","ฟA Turno ?","To Shift ?","mv_ch4","C",3,0,0,"G","","mv_par04","","","","ZZ","","","","","","","","","","","","","","","","","","","","","SR6","S","","",""} )
Aadd( aRegs,{ cPerg, "05","Matricula De ?","ฟDe Matricula ?","From Registration ?","mv_ch5","C",6,0,0,"G","","mv_par05","","","","","","","","","","","","","","","","","","","","","","","","","SRA","S","","",""} )
Aadd( aRegs,{ cPerg, "06","Matricula At้ ?","ฟA Matricula ?","To Registration ?","mv_ch6","C",6,0,0,"G","","mv_par06","","","","ZZZZZZ","","","","","","","","","","","","","","","","","","","","","SRA","S","","",""} )
Aadd( aRegs,{ cPerg, "07","Regra Apontam. De ?","ฟDe Regla de Apunte ?","From Annotat. Rule ?","mv_ch7","C",2,0,0,"G","","mv_par07","","","","","","","","","","","","","","","","","","","","","","","","","SPA","S","","",""} )
Aadd( aRegs,{ cPerg, "08","Regra Apontam. Ate ?","ฟA  Regla de Apunte ?","To Annotat. Rule ?","mv_ch8","C",2,0,0,"G","naovazio","mv_par08","","","","ZZ","","","","","","","","","","","","","","","","","","","","","SPA","S","","",""} )
Aadd( aRegs,{ cPerg, "09","Situa็๕es a gerar ?","ฟSituac. a generar ?","Situation to Gener. ?","mv_ch9","C",5,0,0,"G","fSituacao","mv_par09","","",""," ADFT","","","","","","","","","","","","","","","","","","","","","","S","","",""} )
Aadd( aRegs,{ cPerg, "10","Categorias a gerar ?","ฟCateg. a generar ?","Categ. to Generate ?","mv_cha","C",15,0,0,"G","fCategoria","mv_par10","","","","ACDEGHMPST","","","","","","","","","","","","","","","","","","","","","","S","","",""} )
Aadd( aRegs,{ cPerg, "11","Sindicato De ?","ฟDe Sindicato ?","From Labor Union ?","mv_chb","C",2,0,0,"G","","mv_par11","","","","","","","","","","","","","","","","","","","","","","","","","","S","","",""} )
Aadd( aRegs,{ cPerg, "12","Sindicato Ate ?","ฟA  Sindicato ?","To Labor Union ?","mv_chc","C",2,0,0,"G","","mv_par12","","","","ZZ","","","","","","","","","","","","","","","","","","","","","","S","","",""} )
Aadd( aRegs,{ cPerg, "13","Processamento ?"," ?"," ?","mv_chd","N",1,0,1,"C","","mv_par13","Compensa็ใo","Compensa็ใo","Compensa็ใo","","","Limpeza","Limpeza","Limpeza","","","","","","","","","","","","","","","","","","S","","",""} )
Aadd( aRegs,{ cPerg, "14","Data Inicial ?","ฟIngreso Fc.Inicial ?","Income Initial Date ?","MV_CHe","D",8,0,0,"G","","mv_par14","","","","01/01/2004","","","","","","","","","","","","","","","","","","","","","","S","","",""} )
Aadd( aRegs,{ cPerg, "15","Data Final ?","ฟIngreso Fc.Final ?","Income Final Date ?","MV_CHf","D",8,0,0,"G","","mv_par15","","","","01/01/2004","","","","","","","","","","","","","","","","","","","","","","S","","",""} )

For i:=1 to Len(aRegs)
	If !SX1->(dbSeek(cPerg+aRegs[i,2]))
		RecLock("SX1",.T.)
		For j:=1 to SX1->(FCount())
			If j <= Len(aRegs[i])
				FieldPut(j,aRegs[i,j])
			Endif
		Next
		SX1->(MsUnlock())
	Endif
Next

Return( NIL )

/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
ฑฑษออออออออออัอออออออออออหอออออออัออออออออออออออออออออหออออออัอออออออออออออปฑฑ
ฑฑบPrograma  ณfLimpaComp บAutor  ณPRIMAINFO           บ Data ณ  13/12/08   บฑฑ
ฑฑฬออออออออออุอออออออออออสอออออออฯออออออออออออออออออออสออออออฯอออออออออออออนฑฑ
ฑฑบDesc.     ณ Limpeza de data de compensacao e residuo de compensacao.    บฑฑ
ฑฑฬออออออออออุอออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออนฑฑ
ฑฑบUso       ณ Ponto Eletronico                                            บฑฑ
ฑฑศออออออออออฯอออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออผฑฑ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿*/
Static Function fLimpaComp()

Local cQueryUpd	:= ""
Local cCatQuery	:= ""
Local cSitQuery	:= ""
Local nReg		:= 1

//-- Categoria
For nReg:=1 to Len(cCategoria)
	cCatQuery += "'"+Subs(cCategoria,nReg,1)+"'"
	If ( nReg+1 ) <= Len(cCategoria)
		cCatQuery += "," 
	Endif
Next nReg

//-- Situacao
For nReg:=1 to Len(cSituacao)
	cSitQuery += "'"+Subs(cSituacao,nReg,1)+"'"
	If ( nReg+1 ) <= Len(cSituacao)
		cSitQuery += "," 
	Endif
Next nReg     

//--Limpeza dos campos de data da compensacao e saldo compensado
//--Avalia os parametros preenchidos pelo usuario e se o campo Data da compensacao ja esta preechido.
cQueryUpd	:= " UPDATE "
cQueryUpd	+= RetSqlName("SPI")+" "
cQueryUpd	+= " SET "
cQueryUpd	+= " PI_DTCOMP = '        ', PI_SLDCOMP = 0, PI_DTBAIX = '        ', PI_STATUS = ' '"
cQueryUpd	+= " WHERE "
cQueryUpd	+= " D_E_L_E_T_ = ' ' "
cQueryUpd	+= " AND PI_DATA BETWEEN '"+dtos(dDataIni)+"' AND '"+dtos(dDataFim)+"' "
cQueryUpd	+= " AND PI_DTCOMP <> '        ' "
cQueryUpd	+= " AND EXISTS "
cQueryUpd	+= " (SELECT 1 FROM "+RetSqlName("SRA")+" SRA WHERE "
cQueryUpd	+= " SRA.D_E_L_E_T_ = ' ' "
cQueryUpd	+= " AND SRA.RA_FILIAL = PI_FILIAL AND SRA.RA_MAT = PI_MAT "
cQueryUpd	+= " AND SRA.RA_FILIAL BETWEEN '"+cFilDe+"' AND '"+cFilAte+"' "
cQueryUpd	+= " AND SRA.RA_TNOTRAB BETWEEN '"+cTurnoDe+"' AND '"+cTurnoAte+"' "
cQueryUpd	+= " AND SRA.RA_MAT BETWEEN '"+cMatDe+"' AND '"+cMatAte+"' "
cQueryUpd	+= " AND SRA.RA_REGRA BETWEEN '"+cRegraDe+"' AND '"+cRegraAte+"' "
cQueryUpd	+= " AND SRA.RA_SITFOLH IN("+cSitQuery+") "
cQueryUpd	+= " AND SRA.RA_CATFUNC IN("+cCatQuery+") "
cQueryUpd	+= " AND SRA.RA_SINDICA BETWEEN '"+cSindDe+"' AND '"+cSindAte+"') "
TcSqlExec( cQueryUpd )

//--Limpeza dos registros dos eventos de saldo a compensar
cQueryUpd	:= " UPDATE "
cQueryUpd	+= RetSqlName("SPI")+" "
cQueryUpd	+= " SET "
cQueryUpd	+= " R_E_C_D_E_L_ = R_E_C_N_O_, D_E_L_E_T_ = '*' "
cQueryUpd	+= " WHERE "
cQueryUpd	+= " D_E_L_E_T_ = ' ' "
cQueryUpd	+= " AND PI_DATA BETWEEN '"+dtos(dDataIni)+"' AND '"+dtos(dDataFim)+"' "
cQueryUpd	+= " AND PI_PD IN('998','999') "
cQueryUpd	+= " AND EXISTS "
cQueryUpd	+= " (SELECT 1 FROM "+RetSqlName("SRA")+" SRA WHERE "
cQueryUpd	+= " SRA.D_E_L_E_T_ = ' ' "
cQueryUpd	+= " AND SRA.RA_FILIAL = PI_FILIAL AND SRA.RA_MAT = PI_MAT "
cQueryUpd	+= " AND SRA.RA_FILIAL BETWEEN '"+cFilDe+"' AND '"+cFilAte+"' "
cQueryUpd	+= " AND SRA.RA_TNOTRAB BETWEEN '"+cTurnoDe+"' AND '"+cTurnoAte+"' "
cQueryUpd	+= " AND SRA.RA_MAT BETWEEN '"+cMatDe+"' AND '"+cMatAte+"' "
cQueryUpd	+= " AND SRA.RA_REGRA BETWEEN '"+cRegraDe+"' AND '"+cRegraAte+"' "
cQueryUpd	+= " AND SRA.RA_SITFOLH IN("+cSitQuery+") "
cQueryUpd	+= " AND SRA.RA_CATFUNC IN("+cCatQuery+") "
cQueryUpd	+= " AND SRA.RA_SINDICA BETWEEN '"+cSindDe+"' AND '"+cSindAte+"') "
TcSqlExec( cQueryUpd )

Return
