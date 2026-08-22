#include 'Totvs.ch'
#Include "AP5Mail.ch"
#Include "Protheus.ch"

user function MbMapaVenda()

Private aSuper := {'976','977','980','979','981','975','972','989'}
//Private aSuper := {'981','975','974'}
//Private aSuper := {'981'}
Private cSuper := ''
Private cnome := ''
Private lPdf 
Private lMenu := .F.

If FunName() !="MBMAPAVENDA"
  RPCSetType(3)
  MsgRun("Preparando Ambiente","Mapa de Vendas" , { || RPCSetEnv( '01', '01', ,,,, {}) } )
Else
  aSuper := {'001'}
  lMenu := .T.
EndIf

If !lMenu

For s := 1 to Len(aSuper)
    
    cSuper := aSuper[s]
    aFiles :={}
    dbSelectArea('SA3')
    dbSetOrder(1)
    dbSeek(xfilial('SA3')+cSuper)
    cNome := 'RC-'+AllTrim(SA3->A3_COD)+'-'+AllTrim(SA3->A3_NOME)
  
    For m := 1 To 2
      lPdf := m == 2

      oReport := ReportDef()
      oReport:PrintDialog()
    
      If lPdf
        __CopyFile( GetTempPath()+'totvsprinter\'+Replace(oReport:cFile,'.tmp','.tmp.pdf') , '\reportjob\'+Replace(oReport:cFile,'.tmp','.pdf') )
        //aAdd(aFiles,{'\reportjob\'+Replace(oReport:cFile,'.tmp','.pdf')})
        cFiles += ';\reportjob\'+Replace(oReport:cFile,'.tmp','.pdf')
      Else
        //aAdd(aFiles,{oReport:cFile})
        cFiles := oReport:cFile
      EndIf
      
    Next m
      
      cDest := 'tic02@plasticos.com.br;'+AllTrim( GetNewPar('MB_MAILMAP',''))+';'+AllTrim(SA3->A3_EMAIL)
      
      cTitulo := 'Mapa de Vendas Plásticos MB - PDF/Excel ['+Dtoc(Date())+'] '+cNome
    
      u_MBEnvMail(cTitulo,CDEST,'Mapa de Venda, modelo novo.',cTitulo,cFiles)

Next s

RPCClearEnv()

Else

  cNome := 'MAPAGERAL'
  cSuper := '001'
  oReport := ReportDef()
  oReport:PrintDialog()

EndIf

Return()

Static Function ReportDef()
Local oReport
Local oSection1
Local aOrdem := {}	          
Local cPerg := ''    
Local aMeses := {'Janeiro','Fevereiro','Março','Abril','Maio','Junho','Julho','Agosto','Setembro','Outubro','Novembro','Dezembro'}

oReport := TReport():New("MAPAVENDA1_"+Replace(Time(),':',''),'Mapa de Vendas-'+cNome+'-'+aMeses[MONTH(Date())], cPerg, {|oReport| ReportPrint(oReport)},'Mapa de Vendas3 '+aMeses[MONTH(Date())] )
oReport:SetLandScape(.T.)
//oReport:SetTotalInLine(.T.)		//Imprime o total em linha

oSection1 := TRSection():New(oReport,'Mapa de Vendas - '+trim(cSuper)+' - '+aMeses[MONTH(Date())],,aOrdem)

If !lMenu

  If lPdf
    oReport:nDevice     := 6//-- Gera arquivo PDF
  Else
    oReport:nDevice     := 4//-- Gera arquivo Excel
  EndIf

  oReport:nRemoteType := NO_REMOTE

  If lPdf
    oReport:cFile       := '\reportjob\MAPA_'+replace(dToc(Date()),'/','_')+'-'+Replace(Time(),':','')+'_'+Replace(cNome,' ','_')+'.pdf'
  Else
    oReport:cFile       := '\reportjob\MAPA_'+replace(dToc(Date()),'/','_')+'-'+Replace(Time(),':','')+'_'+Replace(cNome,' ','_')+'.xml'
  EndIf
  oReport:SetEnvironment(1)//1-Server e 2-Cliente
  If lPdf
    oReport:cPathPDF := '\reportjob\' //GetTempPath()
  EndIf

  If !lPdf
    oReport:nExcelPrintType := 1
  EndIf

  If lPdf
    oReport:setFile('MAPA_'+replace(dToc(Date()),'/','_')+'-'+Replace(Time(),':','')+'_'+Replace(cNome,' ','_'))
    oReport:SetViewPDF(.F.)
  EndIf

EndIf

TRCell():New(oSection1, "RC"      , , 'RC'               ,                   , 50, .F.,)
TRCell():New(oSection1, "CONEXAO" , , 'Ult.Conexão (3 Dias)'   ,             , 25, .F.,)

If lMenu
  TRCell():New(oSection1, "SUPERVIS", , 'Supervisor',                   , 50, .F.,)
  TRCell():New(oSection1, "UF", , 'Uf',                                 , 50, .F.,)
EndIf

TRCell():New(oSection1, "CARTEIRA", , 'Clientes Carteira',                   , 10, .F.,)
TRCell():New(oSection1, "POSITIVA", , 'Positivação'      ,                   , 10, .F.,)
TRCell():New(oSection1, "METAV"   , , 'Objetivo Venda'       , '@E 99,999,999.99', 20, .F.,)
TRCell():New(oSection1, "PMETAV"   , , '% Objetivo Venda'    , '@E 999,99%', 20, .F.,)
TRCell():New(oSection1, "METAP"   , , 'Objetivo Positivação' ,                   , 10, .F.,)
TRCell():New(oSection1, "PMETAP"  , , '% Objetivo Positivação' ,'@E 999,99%'     , 10, .F.,)
TRCell():New(oSection1, "MUNIC"   , , 'Municipios'        , '@E 999'         , 10, .F.,)
TRCell():New(oSection1, "QPEDIDOS", , 'Pedidos Mês'      , '@E 99,999'       , 10, .F.,)
TRCell():New(oSection1, "VPEDIDOS", , 'Total Pedidos'    , '@E 99,999,999.99', 15, .F.,)
TRCell():New(oSection1, "VPEDABER", , 'Pedidos Abertos'  , '@E 99,999,999.99', 15, .F.,)
TRCell():New(oSection1, "VPEDFAT" , , 'Pedidos Faturados', '@E 99,999,999.99', 15, .F.,)
If !lPdf
  TRCell():New(oSection1,"DIA01"    , ,'Dia 01'   ,'@E 99,999,999.99' , 15  ,.F.,)
  TRCell():New(oSection1,"DIA02"    , ,'Dia 02'   ,'@E 99,999,999.99' , 15  ,.F.,)
  TRCell():New(oSection1,"DIA03"    , ,'Dia 03'   ,'@E 99,999,999.99' , 15  ,.F.,)
  TRCell():New(oSection1,"DIA04"    , ,'Dia 04'   ,'@E 99,999,999.99' , 15  ,.F.,)
  TRCell():New(oSection1,"DIA05"    , ,'Dia 05'   ,'@E 99,999,999.99' , 15  ,.F.,)
  TRCell():New(oSection1,"DIA06"    , ,'Dia 06'   ,'@E 99,999,999.99' , 15  ,.F.,)
  TRCell():New(oSection1,"DIA07"    , ,'Dia 07'   ,'@E 99,999,999.99' , 15  ,.F.,)
  TRCell():New(oSection1,"DIA08"    , ,'Dia 08'   ,'@E 99,999,999.99' , 15  ,.F.,)
  TRCell():New(oSection1,"DIA09"    , ,'Dia 09'   ,'@E 99,999,999.99' , 15  ,.F.,)
  TRCell():New(oSection1,"DIA10"    , ,'Dia 10'   ,'@E 99,999,999.99' , 15  ,.F.,)
  TRCell():New(oSection1,"DIA11"    , ,'Dia 11'   ,'@E 99,999,999.99' , 15  ,.F.,)
  TRCell():New(oSection1,"DIA12"    , ,'Dia 12'   ,'@E 99,999,999.99' , 15  ,.F.,)
  TRCell():New(oSection1,"DIA13"    , ,'Dia 13'   ,'@E 99,999,999.99' , 15  ,.F.,)
  TRCell():New(oSection1,"DIA14"    , ,'Dia 14'   ,'@E 99,999,999.99' , 15  ,.F.,)
  TRCell():New(oSection1,"DIA15"    , ,'Dia 15'   ,'@E 99,999,999.99' , 15  ,.F.,)
  TRCell():New(oSection1,"DIA16"    , ,'Dia 16'   ,'@E 99,999,999.99' , 15  ,.F.,)
  TRCell():New(oSection1,"DIA17"    , ,'Dia 17'   ,'@E 99,999,999.99' , 15  ,.F.,)
  TRCell():New(oSection1,"DIA18"    , ,'Dia 18'   ,'@E 99,999,999.99' , 15  ,.F.,)
  TRCell():New(oSection1,"DIA19"    , ,'Dia 19'   ,'@E 99,999,999.99' , 15  ,.F.,)
  TRCell():New(oSection1,"DIA20"    , ,'Dia 20'   ,'@E 99,999,999.99' , 15  ,.F.,)
  TRCell():New(oSection1,"DIA21"    , ,'Dia 21'   ,'@E 99,999,999.99' , 15  ,.F.,)
  TRCell():New(oSection1,"DIA22"    , ,'Dia 22'   ,'@E 99,999,999.99' , 15  ,.F.,)
  TRCell():New(oSection1,"DIA23"    , ,'Dia 23'   ,'@E 99,999,999.99' , 15  ,.F.,)
  TRCell():New(oSection1,"DIA24"    , ,'Dia 24'   ,'@E 99,999,999.99' , 15  ,.F.,)
  TRCell():New(oSection1,"DIA25"    , ,'Dia 25'   ,'@E 99,999,999.99' , 15  ,.F.,)
  TRCell():New(oSection1,"DIA26"    , ,'Dia 26'   ,'@E 99,999,999.99' , 15  ,.F.,)
  TRCell():New(oSection1,"DIA27"    , ,'Dia 27'   ,'@E 99,999,999.99' , 15  ,.F.,)
  TRCell():New(oSection1,"DIA28"    , ,'Dia 28'   ,'@E 99,999,999.99' , 15  ,.F.,)
  TRCell():New(oSection1,"DIA29"    , ,'Dia 29'   ,'@E 99,999,999.99' , 15  ,.F.,)
  TRCell():New(oSection1,"DIA30"    , ,'Dia 30'   ,'@E 99,999,999.99' , 15  ,.F.,)
  TRCell():New(oSection1,"DIA31"    , ,'Dia 31'   ,'@E 99,999,999.99' , 15  ,.F.,)
EndIf
return(oReport)

Static Function ReportPrint(oReport)

Local oSection1	:= oReport:Section(1) 
Local nOrdem 	:= oSection1:GetOrder()
Local oBreak
Local aDados    := {}
Private _cAlias := GetNextAlias()
fDados()

oSection1:Cell("RC"       ):SetBlock( { || (_cAlias)->RC      })

If lMenu
  oSection1:Cell("SUPERVIS"       ):SetBlock( { || (_cAlias)->SUPERVIS      })
  oSection1:Cell("UF"       ):SetBlock( { || (_cAlias)->UF     })
EndIf

oSection1:Cell("CONEXAO"  ):SetBlock( { || (_cAlias)->CONEXAO      })
oSection1:Cell("CARTEIRA" ):SetBlock( { || (_cAlias)->CARTEIRA   })
oSection1:Cell("POSITIVA" ):SetBlock( { || (_cAlias)->POSITIVA  })
oSection1:Cell("METAV"    ):SetBlock( { || (_cAlias)->METAV   })
oSection1:Cell("PMETAV"   ):SetBlock( { || ((_cAlias)->VPEDIDOS / (_cAlias)->METAV)*100     })
oSection1:Cell("METAP"    ):SetBlock( { || (_cAlias)->METAP     })
oSection1:Cell("PMETAP"   ):SetBlock( { || ((_cAlias)->POSITIVA / (_cAlias)->METAP)*100     })
oSection1:Cell("MUNIC"    ):SetBlock( { || (_cAlias)->MUNICIPIOS   })
oSection1:Cell("QPEDIDOS" ):SetBlock( { || (_cAlias)->QPEDIDOS     })
oSection1:Cell("VPEDIDOS" ):SetBlock( { || (_cAlias)->VPEDIDOS     })
oSection1:Cell("VPEDABER" ):SetBlock( { || (_cAlias)->VPEDABER     })
oSection1:Cell("VPEDFAT"  ):SetBlock( { || (_cAlias)->VPEDFAT     })
If !lPdf
  oSection1:Cell("DIA01"    ):SetBlock( { || (_cAlias)->DIA01    })
  oSection1:Cell("DIA02"    ):SetBlock( { || (_cAlias)->DIA02    })
  oSection1:Cell("DIA03"    ):SetBlock( { || (_cAlias)->DIA03    })
  oSection1:Cell("DIA04"    ):SetBlock( { || (_cAlias)->DIA04    })
  oSection1:Cell("DIA05"    ):SetBlock( { || (_cAlias)->DIA05    })
  oSection1:Cell("DIA06"    ):SetBlock( { || (_cAlias)->DIA06    })
  oSection1:Cell("DIA07"    ):SetBlock( { || (_cAlias)->DIA07    })
  oSection1:Cell("DIA08"    ):SetBlock( { || (_cAlias)->DIA08    })
  oSection1:Cell("DIA09"    ):SetBlock( { || (_cAlias)->DIA09    })
  oSection1:Cell("DIA10"    ):SetBlock( { || (_cAlias)->DIA10    })
  oSection1:Cell("DIA11"    ):SetBlock( { || (_cAlias)->DIA11    })
  oSection1:Cell("DIA12"    ):SetBlock( { || (_cAlias)->DIA12    })
  oSection1:Cell("DIA13"    ):SetBlock( { || (_cAlias)->DIA13    })
  oSection1:Cell("DIA14"    ):SetBlock( { || (_cAlias)->DIA14    })
  oSection1:Cell("DIA15"    ):SetBlock( { || (_cAlias)->DIA15    })
  oSection1:Cell("DIA16"    ):SetBlock( { || (_cAlias)->DIA16    })
  oSection1:Cell("DIA17"    ):SetBlock( { || (_cAlias)->DIA17    })
  oSection1:Cell("DIA18"    ):SetBlock( { || (_cAlias)->DIA18    })
  oSection1:Cell("DIA19"    ):SetBlock( { || (_cAlias)->DIA19    })
  oSection1:Cell("DIA20"    ):SetBlock( { || (_cAlias)->DIA20    })
  oSection1:Cell("DIA21"    ):SetBlock( { || (_cAlias)->DIA21    })
  oSection1:Cell("DIA22"    ):SetBlock( { || (_cAlias)->DIA22    })
  oSection1:Cell("DIA23"    ):SetBlock( { || (_cAlias)->DIA23    })
  oSection1:Cell("DIA24"    ):SetBlock( { || (_cAlias)->DIA24    })
  oSection1:Cell("DIA25"    ):SetBlock( { || (_cAlias)->DIA25    })
  oSection1:Cell("DIA26"    ):SetBlock( { || (_cAlias)->DIA26    })
  oSection1:Cell("DIA27"    ):SetBlock( { || (_cAlias)->DIA27    })
  oSection1:Cell("DIA28"    ):SetBlock( { || (_cAlias)->DIA28    })
  oSection1:Cell("DIA29"    ):SetBlock( { || (_cAlias)->DIA29    })
  oSection1:Cell("DIA30"    ):SetBlock( { || (_cAlias)->DIA30    })
  oSection1:Cell("DIA31"    ):SetBlock( { || (_cAlias)->DIA31    })
EndIf
//oSection1:SetLineBreak(.f.)		//Quebra de linha automatica
oBreak1 := TRBreak():New( oSection1,{||.T.} ,{ ||'Total RCs'}) // "Total da RCAS"

TRFunction():New(oSection1:Cell("CARTEIRA")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
TRFunction():New(oSection1:Cell("POSITIVA")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
TRFunction():New(oSection1:Cell("METAV")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
TRFunction():New(oSection1:Cell("METAP")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
TRFunction():New(oSection1:Cell("QPEDIDOS")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
TRFunction():New(oSection1:Cell("VPEDIDOS")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
TRFunction():New(oSection1:Cell("VPEDABER")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
TRFunction():New(oSection1:Cell("VPEDFAT")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
If !lPdf
  TRFunction():New(oSection1:Cell("DIA01")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
  TRFunction():New(oSection1:Cell("DIA02")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
  TRFunction():New(oSection1:Cell("DIA03")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
  TRFunction():New(oSection1:Cell("DIA04")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
  TRFunction():New(oSection1:Cell("DIA05")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
  TRFunction():New(oSection1:Cell("DIA06")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
  TRFunction():New(oSection1:Cell("DIA07")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
  TRFunction():New(oSection1:Cell("DIA08")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
  TRFunction():New(oSection1:Cell("DIA09")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
  TRFunction():New(oSection1:Cell("DIA10")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
  TRFunction():New(oSection1:Cell("DIA11")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
  TRFunction():New(oSection1:Cell("DIA12")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
  TRFunction():New(oSection1:Cell("DIA13")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
  TRFunction():New(oSection1:Cell("DIA14")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
  TRFunction():New(oSection1:Cell("DIA15")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
  TRFunction():New(oSection1:Cell("DIA16")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
  TRFunction():New(oSection1:Cell("DIA17")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
  TRFunction():New(oSection1:Cell("DIA18")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
  TRFunction():New(oSection1:Cell("DIA19")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
  TRFunction():New(oSection1:Cell("DIA20")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
  TRFunction():New(oSection1:Cell("DIA21")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
  TRFunction():New(oSection1:Cell("DIA22")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
  TRFunction():New(oSection1:Cell("DIA23")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
  TRFunction():New(oSection1:Cell("DIA24")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
  TRFunction():New(oSection1:Cell("DIA25")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
  TRFunction():New(oSection1:Cell("DIA26")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
  TRFunction():New(oSection1:Cell("DIA27")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
  TRFunction():New(oSection1:Cell("DIA28")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
  TRFunction():New(oSection1:Cell("DIA29")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
  TRFunction():New(oSection1:Cell("DIA30")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
  TRFunction():New(oSection1:Cell("DIA31")	,, "SUM"	,oBreak1 	,,,	,.F.,.F.,.F.,oSection1)
EndIf
oSection1:SetHeaderPage(.F.)
oSection1:Init()

If (_cAlias)->(Eof())
	MsgAlert('Não Existe informação a ser impressa')
	Return()
Else
	While !(_cAlias)->(Eof())
  	oSection1:PrintLine()	
	(_cAlias)->(dbSkip())
	EndDo
EndIf
oSection1:Finish()
(_cAlias)->(dbCloseArea())

Return()

Static Function fDados()

Local cQuery := ''
Local aArea := GetArea()
Local cAnoMes := substr(dtos(date()),1,6)
Local cPrimeiro := cAnoMes+'01'
Local cRlf := Chr(13)+Chr(10)


//C5_XEST IN('AM','RR','AP','PA','TO','RO','AC') THEN '975'	
//C5_XEST IN('MA','PI','CE','RN','PE','PB','SE','AL','BA') THEN '981' 
//ELSE '519'
cEstNO := "IN('AM','RR','AP','PA','TO','RO','AC') " //975
cEstNE := "IN('MA','PI','CE','RN','PE','PB','SE','AL','BA') " //981
cEstOU := "NOT IN('MA','PI','CE','RN','PE','PB','SE','AL','BA','AM','RR','AP','PA','TO','RO','AC') "//974


cQuery := "SELECT * FROM ( "+crlf
cQuery += "SELECT RTRIM(A3_COD)+'-'+ RTRIM(A3_NOME) RC, "+crlf
cQuery += "(SELECT TRIM(A3_COD)+'-'+TRIM(A3_NOME) FROM SA3010 X WHERE X.A3_FILIAL = '  ' AND X.A3_COD = SA3.A3_SUPER AND X.D_E_L_E_T_ ='  ') SUPERVIS, "+crlf
cQuery += "(SELECT A3_EST FROM SA3010 X WHERE X.A3_FILIAL = '  ' AND X.A3_COD = SA3.A3_SUPER AND X.D_E_L_E_T_ ='  ') UF, "+crlf
cQuery += "( SELECT COUNT(A1_COD) FROM SA1010 SA1 WHERE A1_FILIAL = '  ' " 
Do Case 
  Case cSuper =="975"
    cQuery += "AND A1_EST "+cEstNO
  Case cSuper == "981"
    cQuery += "AND A1_EST "+cEstNE
  Case cSuper == "974"
    cQuery += "AND A1_EST "+cEstOU
EndCase
cQuery += " AND A1_VEND = A3_COD AND SA1.D_E_L_E_T_ = ' ')CARTEIRA, "+crlf
cQuery += "(SELECT COUNT(CNPJ) FROM ( "+crlf
cQuery += "    SELECT COUNT(C5_NUM)CNPJ FROM SC5010 C5, SA1010 A1, SA3010 A3 "+crlf
cQuery += "	WHERE C5.C5_FILIAL = '01' AND C5.C5_VEND1 = A3.A3_COD "+crlf
cQuery += "	AND C5.C5_CLIENT = A1_COD AND C5.C5_LOJACLI = A1.A1_LOJA "+crlf
cQuery += "	AND C5.C5_EMISSAO  >='"+cPrimeiro+"' "+crlf
cQuery += "	AND C5.D_E_L_E_T_ = ' ' "+crlf
cQuery += "	AND A1.D_E_L_E_T_ = ' ' "+crlf

Do Case 
  Case cSuper =="975"
    cQuery += "AND A1_EST "+cEstNO
  Case cSuper == "981"
    cQuery += "AND A1_EST "+cEstNE
  Case cSuper == "974"
    cQuery += "AND A1_EST "+cEstOU
EndCase

cQuery += "	AND A3.A3_COD =SA3.A3_COD "+crlf
cQuery += "	GROUP BY CASE WHEN A1_GRPVEN = '     ' THEN A1_COD+A1_LOJA ELSE A1_GRPVEN END "+crlf
cQuery += ") AS RESULT ) POSITIVA, "+crlf

cQuery += "(SELECT COUNT(MUNI) FROM ( "+crlf
cQuery += "	SELECT COUNT(A1_CODMUN)MUNI FROM SC5010 C5, SA1010 A1, SA3010 A3 "+crlf
cQuery += "	WHERE C5.C5_FILIAL = '01' AND C5.C5_VEND1 = A3.A3_COD "+crlf
cQuery += "	AND C5.C5_CLIENT = A1_COD AND C5.C5_LOJACLI = A1.A1_LOJA "+crlf
cQuery += "	AND C5.C5_EMISSAO  >='"+cPrimeiro+"' "+crlf
cQuery += "	AND C5.D_E_L_E_T_ = ' ' "+crlf
cQuery += "	AND A1.D_E_L_E_T_ = ' ' "+crlf

cQuery += "	AND A3.A3_COD =SA3.A3_COD "+crlf
cQuery += "	GROUP BY CASE WHEN A1_GRPVEN = '     ' THEN A1_COD+A1_LOJA ELSE A1_GRPVEN END "+crlf
cQuery += ") AS RESULT ) MUNICIPIOS, "+crlf
cQuery += "( "+crlf
cQuery += "	SELECT "+crlf
cQuery += "ISNULL( MAX( CAST(CON_DATA AS VARCHAR(10))  +'|'+ CAST(CON_HORA AS VARCHAR(5))+'      ' ),'SEM CONEXAO') "+crlf
//cQuery += "	ISNULL( MAX( CAST(CON_HORA AS VARCHAR(5))+'      ' ),'SEM CONEXAO') "
cQuery += "	FROM AND_CONEXAO "+crlf
cQuery += "	WHERE REPLACE(CON_DATA,'-','') >=  FORMAT (getdate ()-3, 'yyyyMMdd') "+crlf

cQuery += "	AND CON_REPRES = SA3.A3_COD "+crlf
cQuery += ")CONEXAO, "+crlf
cQuery += "( "+crlf
cQuery += "	SELECT "+crlf
cQuery += "	CASE WHEN ISNULL( MAX( CAST(CON_HORA AS VARCHAR(5))+'      ' ),'SEM CONEXAO') = 'SEM CONEXAO' THEN 1 ELSE 2 END  "+crlf
cQuery += "	FROM AND_CONEXAO "+crlf
cQuery += "	WHERE REPLACE(CON_DATA,'-','') >=  FORMAT (getdate ()-3, 'yyyyMMdd') "+crlf

cQuery += "	AND CON_REPRES = SA3.A3_COD "+crlf
cQuery += ")CONEXAO2,"+crlf

Do Case 
  Case cSuper =="975"
    cQrCT := "AND CT_REGIAO ='001' "
  Case cSuper == "981"
    cQrCT := "AND CT_REGIAO ='008' "
  Case cSuper == "974"
    cQrCT := "AND CT_REGIAO ='   ' "
  OtherWise
    cQrCt := " "
EndCase

cQuery += "ISNULL((SELECT top 1 CT_VALOR FROM SCT010 SCT WHERE CT_FILIAL = '01' AND SUBSTRING(CT_DATA,1,6)='"+cAnoMes+"' AND CT_VEND = A3_COD AND SCT.D_E_L_E_T_ = ' ' "+cQrCT+" ),0)METAV,"+crlf
cQuery += "ISNULL((SELECT top 1 CT_QUANT FROM SCT010 SCT WHERE CT_FILIAL = '01' AND SUBSTRING(CT_DATA,1,6)='"+cAnoMes+"' AND CT_VEND = A3_COD AND SCT.D_E_L_E_T_ = ' ' "+cQrCT+"),0)METAP,"+crlf

Do Case 
  Case cSuper =="975"
    cFiltro := "AND C5_XEST "+cEstNO
  Case cSuper == "981"
    cFiltro := "AND C5_XEST "+cEstNE
  Case cSuper == "974"
    cFiltro := "AND C5_XEST "+cEstOU
  OTHERWISE
    cFiltro := ""
EndCase

cQuery += "(SELECT COUNT(C5_NUM) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_VEND1 =A3_COD AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cPrimeiro+"' ) QPEDIDOS,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cprimeiro+"' ) VPEDIDOS,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cprimeiro+"' AND C5_NOTA = '      ') VPEDABER,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cprimeiro+"' AND C5_NOTA != '      ') VPEDFAT,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cprimeiro+"' AND SUBSTRING(C5_EMISSAO,1,6)='"+cAnoMes+"' AND SUBSTRING(C5_EMISSAO,7,2)='01' ) DIA01,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cprimeiro+"' AND SUBSTRING(C5_EMISSAO,1,6)='"+cAnoMes+"' AND SUBSTRING(C5_EMISSAO,7,2)='02' ) DIA02,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cprimeiro+"' AND SUBSTRING(C5_EMISSAO,1,6)='"+cAnoMes+"' AND SUBSTRING(C5_EMISSAO,7,2)='03' ) DIA03,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cprimeiro+"' AND SUBSTRING(C5_EMISSAO,1,6)='"+cAnoMes+"' AND SUBSTRING(C5_EMISSAO,7,2)='04' ) DIA04,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cprimeiro+"' AND SUBSTRING(C5_EMISSAO,1,6)='"+cAnoMes+"' AND SUBSTRING(C5_EMISSAO,7,2)='05' ) DIA05,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cprimeiro+"' AND SUBSTRING(C5_EMISSAO,1,6)='"+cAnoMes+"' AND SUBSTRING(C5_EMISSAO,7,2)='06' ) DIA06,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cprimeiro+"' AND SUBSTRING(C5_EMISSAO,1,6)='"+cAnoMes+"' AND SUBSTRING(C5_EMISSAO,7,2)='07' ) DIA07,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cprimeiro+"' AND SUBSTRING(C5_EMISSAO,1,6)='"+cAnoMes+"' AND SUBSTRING(C5_EMISSAO,7,2)='08' ) DIA08,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cprimeiro+"' AND SUBSTRING(C5_EMISSAO,1,6)='"+cAnoMes+"' AND SUBSTRING(C5_EMISSAO,7,2)='09' ) DIA09,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cprimeiro+"' AND SUBSTRING(C5_EMISSAO,1,6)='"+cAnoMes+"' AND SUBSTRING(C5_EMISSAO,7,2)='10' ) DIA10,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cprimeiro+"' AND SUBSTRING(C5_EMISSAO,1,6)='"+cAnoMes+"' AND SUBSTRING(C5_EMISSAO,7,2)='11' ) DIA11,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cprimeiro+"' AND SUBSTRING(C5_EMISSAO,1,6)='"+cAnoMes+"' AND SUBSTRING(C5_EMISSAO,7,2)='12' ) DIA12,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cprimeiro+"' AND SUBSTRING(C5_EMISSAO,1,6)='"+cAnoMes+"' AND SUBSTRING(C5_EMISSAO,7,2)='13' ) DIA13,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cprimeiro+"' AND SUBSTRING(C5_EMISSAO,1,6)='"+cAnoMes+"' AND SUBSTRING(C5_EMISSAO,7,2)='14' ) DIA14,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cprimeiro+"' AND SUBSTRING(C5_EMISSAO,1,6)='"+cAnoMes+"' AND SUBSTRING(C5_EMISSAO,7,2)='15' ) DIA15,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cprimeiro+"' AND SUBSTRING(C5_EMISSAO,1,6)='"+cAnoMes+"' AND SUBSTRING(C5_EMISSAO,7,2)='16' ) DIA16,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cprimeiro+"' AND SUBSTRING(C5_EMISSAO,1,6)='"+cAnoMes+"' AND SUBSTRING(C5_EMISSAO,7,2)='17' ) DIA17,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cprimeiro+"' AND SUBSTRING(C5_EMISSAO,1,6)='"+cAnoMes+"' AND SUBSTRING(C5_EMISSAO,7,2)='18' ) DIA18,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cprimeiro+"' AND SUBSTRING(C5_EMISSAO,1,6)='"+cAnoMes+"' AND SUBSTRING(C5_EMISSAO,7,2)='19' ) DIA19,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cprimeiro+"' AND SUBSTRING(C5_EMISSAO,1,6)='"+cAnoMes+"' AND SUBSTRING(C5_EMISSAO,7,2)='20' ) DIA20,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cprimeiro+"' AND SUBSTRING(C5_EMISSAO,1,6)='"+cAnoMes+"' AND SUBSTRING(C5_EMISSAO,7,2)='21' ) DIA21,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cprimeiro+"' AND SUBSTRING(C5_EMISSAO,1,6)='"+cAnoMes+"' AND SUBSTRING(C5_EMISSAO,7,2)='22' ) DIA22,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cprimeiro+"' AND SUBSTRING(C5_EMISSAO,1,6)='"+cAnoMes+"' AND SUBSTRING(C5_EMISSAO,7,2)='23' ) DIA23,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cprimeiro+"' AND SUBSTRING(C5_EMISSAO,1,6)='"+cAnoMes+"' AND SUBSTRING(C5_EMISSAO,7,2)='24' ) DIA24,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cprimeiro+"' AND SUBSTRING(C5_EMISSAO,1,6)='"+cAnoMes+"' AND SUBSTRING(C5_EMISSAO,7,2)='25' ) DIA25,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cprimeiro+"' AND SUBSTRING(C5_EMISSAO,1,6)='"+cAnoMes+"' AND SUBSTRING(C5_EMISSAO,7,2)='26' ) DIA26,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cprimeiro+"' AND SUBSTRING(C5_EMISSAO,1,6)='"+cAnoMes+"' AND SUBSTRING(C5_EMISSAO,7,2)='27' ) DIA27,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cprimeiro+"' AND SUBSTRING(C5_EMISSAO,1,6)='"+cAnoMes+"' AND SUBSTRING(C5_EMISSAO,7,2)='28' ) DIA28,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cprimeiro+"' AND SUBSTRING(C5_EMISSAO,1,6)='"+cAnoMes+"' AND SUBSTRING(C5_EMISSAO,7,2)='29' ) DIA29,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cprimeiro+"' AND SUBSTRING(C5_EMISSAO,1,6)='"+cAnoMes+"' AND SUBSTRING(C5_EMISSAO,7,2)='30' ) DIA30,"+crlf
cQuery += "(SELECT ISNULL(SUM(SC5.C5_ZTOTPED),0) FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND C5_ZZTPOPE = '01' AND C5_VEND1 =A3_COD "+cFiltro+" AND SC5.D_E_L_E_T_= ' ' AND C5_EMISSAO >='"+cPrimeiro+"' AND SUBSTRING(C5_EMISSAO,1,6)='"+cAnoMes+"' AND SUBSTRING(C5_EMISSAO,7,2)='31' ) DIA31 "+crlf
cQuery += " FROM SA3010 SA3 "+crlf
cQuery += "WHERE A3_FILIAL = '  ' AND SA3.D_E_L_E_T_ = ' ' "+crlf

Do Case 
  Case cSuper =="975"
    cFiltoR := " OR A3_COD IN('133','308') "
  Case cSuper == "981"
    cFiltoR := " OR A3_COD IN('133','308') "
  Case cSuper == "974"
    cFilToR := " OR A3_COD IN('133','308') "
  OTHERWISE
    cFiltoR := ""
EndCase

cQuery += "AND (A3_GEREN ='"+cSuper+"' or A3_SUPER  = '"+cSuper+"' or A3_ZZDIRCO ='"+cSuper+"'"+cFiltOr+")  "
//cQuery += "AND C5_FILIAL = '01' AND SC5.D_E_L_E_T_= ' ' AND C5_VEND2 = '"+cSuper+"' AND A3_COD = C5_VEND1 "+crlf

cQuery += "AND A3_MSBLQL !='1' "+crlf
cQuery += "AND A3_MSBLQL !='1' AND CASE WHEN A3_MSBLQD = '      ' THEN '999999999' ELSE A3_MSBLQD END >= FORMAT (getdate (), 'yyyyMMdd') "+crlf
cQuery += ") "+crlf
cQuery += "AS RESULT "+crlf
If lMenu
  cquery += "ORDER BY SUPERVIS, CONEXAO2, RC "+crlf
Else
  cQuery += "ORDER BY CONEXAO2 , RC "+crlf
EndIf
cArqDest:=GetTempPath()+"QUERY_MAPA_"+cSuper+".txt"
MemoWrite(cArqDest,cQuery)
dbUseArea( .T., "TOPCONN", TCGENQRY(,,cQuery),_cAlias, .F., .T.)


Return()

Static Function MailVD100(cFileEnv)

Private cSrv  := GetMv("MV_RELSERV") // Servidor Smtp
Private cMail := GetMv("MV_RELACNT") // email@dominio.com.br
Private cPass := GetMv("MV_RELPSW")  // Senha
Private lAuth := GetMv("MV_RELAUTH") // Requer autenticacao?
Private cPswA := GetMv("MV_RELPSW")  // Senha

cMail := 'siga@zeinimport.com.br'
cPass := 'tr0pm!n!&Z*-_$!g@31'
 
cMsg := '<b>Mapa de Vendas</b>'
//cDest := 'wheber@zeinimport.com.br;adriano.oliveira@zeinimport.com.br;atef@zeinimport.com.br;bruno.souza@issam.com.br;andre.silva@zeinimport.com.br;carmina.oliveira@zeinimport.com.br;fabio.teixeira@zeinimport.com.br'
cDest := 'tic02@plasticos.com.br;adriano.oliveira@zeinimport.com.br;atef@zeinimport.com.br;bruno.souza@issam.com.br;andre.silva@zeinimport.com.br;carmina.oliveira@zeinimport.com.br;fabio.teixeira@zeinimport.com.br'


CONNECT SMTP SERVER cSrv ACCOUNT cMail PASSWORD cPass RESULT lResult

lOk := MailAuth(cMail,cPass)

If !lOk
	lOk := QAGetMail()
EndIf

GET MAIL ERROR cError

SEND MAIL FROM cMail To cDest SUBJECT 'Mapa de Vendas ['+Dtoc(Date())+']' BODY cMsg ATTACHMENT cFileEnv RESULT lResult
DISCONNECT SMTP SERVER

Return()
/*
Static Function MailVd100(cFileEnv)

Local oMailServer := TMailManager():New()
Local oMessage := TMailMessage():New()
Local nErro := 0

Private cSrv  := GetMv("MV_RELSERV") // Servidor Smtp
Private cMail := GetMv("MV_RELACNT") // email@dominio.com.br
Private cPass := GetMv("MV_RELPSW")  // Senha
Private lAuth := GetMv("MV_RELAUTH") // Requer autenticacao?
Private cPswA := GetMv("MV_RELPSW")  // Senha

cMail := 'siga@zeinimport.com.br'
cPass := 'si_09*'
oMailServer:setUseTLS(.T.)
oMailServer:Init( "", 'smtp.gmail.com', cMailMail, cPass, 0, 587 )
oMailServer:SetSmtpTimeOut( 120 )
If( (nErro := oMailServer:SmtpConnect()) != 0 )
	MsgInfo( oMailServer:GetErrorString( nErro ),'Não Conectou' )
    conout( "Não conectou.", oMailServer:GetErrorString( nErro ) )
    Return
EndIf

nErr := oMailServer:smtpAuth(cMail, cPass)

If nErr <> 0
	ConOut("[ERROR]Falha ao autenticar: " + oMailServer:getErrorString(nErr))
	Alert("[ERROR]Falha ao autenticar: " + oMailServer:getErrorString(nErr))
	oMailServer:smtpDisconnect()
Endif

oMessage:Clear()
oMessage:cFrom           := 'siga@zeinimport.com.br'
oMessage:cTo             := "wheber@zeinimport.com.br"
//Altere
oMessage:cCc             := ""
oMessage:cBcc            := ""
oMessage:cSubject        := "Mapa de Vendas"
  
cBody           := "<HTML>"
cBody           += "<HEAD><TITLE>Mapa de Vendas</TITLE>"
cBody           += "</HEAD>"
cBody           += "</Html>"
              
oMessage:cBody := cBody
oMessage:MsgBodyType( "text/html" )
oMessage:AttachFile( cFileEnv )
//oMessage:AddAttHTag( 'Content-ID: &lt;ID_siga.jpg&gt;' )
nErro := oMessage:Send( oMailServer )
  If( nErro != 0 )
    conout( "Não enviou o e-mail.", oMailServer:GetErrorString( nErro ) )
    Return
  EndIf
  nErro := oMailServer:SmtpDisconnect()
  If( nErro != 0 )
    conout( "Não desconectou.", oMailServer:GetErrorString( nErro ) )
    Return
  EndIf
  Conout('Email Enviado.')
Return()*/

Static Function Carteira(cCodRCA, lAtiva, nMeses)

Local cAlias := GetNextAlias()
Local cQuery := ""
Local nRet := 0
Default nMeses := 0
Default lAtiva := .F.

cQuery += "SELECT COUNT(*) CLIENTES FROM SA1010 SA1 "
cQuery += "WHERE A1_FILIAL ='  ' "
cQuery += "AND (A1_UREPRES ='"+cCodRCA+"' OR A1_ISVEND = '"+cCodRca+"') "
cQuery += "AND A1_MSBLQL !='1' AND SA1.D_E_L_E_T_ = ' ' "
If nMeses > 0
  lAtiva := .F.
  cQuery += "AND A1_ULTCOM >= '"+Dtos(Date()-(nMeses*30))+"' "
EndIf
If lAtiva
    cQuery += If(nMeses < 0, "AND NOT EXISTS( ", "AND EXISTS( " )
    cQuery += "SELECT * FROM SL1010 SL1 WHERE L1_FILIAL IN('02','03','94') "
    cQuery += "AND L1_TIPO = 'V' AND L1_DOC !='      ' AND L1_SERIE !='   ' "
    cQuery += "AND SL1.D_E_L_E_T_ = ' ' AND L1_CLIENTE = A1_COD "
    cQuery += "AND L1_LOJA = A1_LOJA "
    cQuery += "AND SUBSTR(L1_EMISNF,1,6) = '"+substr(dtos(date()),1,6)+"') "
Endif

dbUseArea( .T., "TOPCONN", TCGENQRY(,,cQuery),cAlias, .F., .T.)
If !(calias)->(Eof())
  nRet := (calias)->CLIENTES
EndIf
(cAlias)->(dbCloseArea())

Return(nRet)
