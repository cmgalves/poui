#INCLUDE "PROTHEUS.CH"
#INCLUDE "REPORT.CH"

/*/{Protheus.doc} RellOGr
@author Edvar Vassaitis
@since 28/11/2020
@version P12
@description Relatório de Logs
/*/
User Function fPrintLog( aLog, cHeader )

    Local oReport

    if !isBlind()
        oReport := ReportDef()
        oReport:PrintDialog()
    else
        fLogMail( aLog, cHeader )
    endif

Return nil

/*/{Protheus.doc} ReportDef
Função de definição do layout do relatório
@author Edvar Vassaitis
@since 17/07/2014
@version P11 R8
@return Objeto Estrutura do relatório
@see http://tdn.totvs.com/display/public/mp/TReport
/*/
Static Function ReportDef()

    Local oReport
    Local oSection

    oReport  := TReport():New("RelLog","Relatorio de Logs",/*cPerg*/, {|oReport| PrintReport( oReport ) },"Este relatorio ira imprimir a relacao de Logs")
    oSection := TRSection():New(oReport,"Logs",{},{"Logs"},/*Campos do SX3*/,/*Campos do SIX*/)

    TRCell():New(oSection,"LOG",,"LOG","",254,,,,,"LEFT")

Return(oReport)

/*/{Protheus.doc} PrintReport
Função para Impressão
@author brEdDewill
@since 17/07/2014
@version P11 R8
@param oReport, objeto, Estrutura do relatório
@see http://tdn.totvs.com/display/public/mp/PrintLine
/*/
Static Function PrintReport(oReport)
    
    Local oSection := oReport:Section(1)

    Local nI    := 0
    Local nLog  := Len(aLog)
    
    //Define Regua de processamento
    oReport:SetMeter( nLog )    

    //inicializo a primeira seção
    oSection:Init()

    For nI := 1 to nLog

        If oReport:Cancel()
            Exit
        EndIf
    
        //Incrementa regua de processamento
        oReport:IncMeter()

        //oSection:Init()
        oSection:Cell("LOG"):SetValue( aLog[nI] )
        oSection:PrintLine()

    Next nI
    
    oSection:Finish()

Return( nil )

Static Function fLogMail( aLog, cHeader )
    local cBody := ""
    local cFrom := Nil
    local cTo   := GetNewPar('MZ_MAILATS','adm01@ellasvd.com.br')
    local cCc   := 'brenda@plasticosmb.com.br'
    local cBcc  := 'dev@flek.solutions'
    local i
    
    cBody += '<!DOCTYPE html>'
    cBody += '<html lang="pt_BR">'
    cBody += '<body>'
    cBody += '    <h3 style="font-family: Roboto, Helvetica, sans-serif;">'
    cBody += cHeader        
    cBody += '    </h3>'
    cBody += '    <hr />'
    for i:=1 to len(alog)
        if left( aLog[i],5) == '-----'
            cBody += '<hr />'
        else
            cBody += '    <p style="font-family: Roboto, Helvetica, sans-serif; font-size: 12px;">'+AllTrim(aLog[i])+'</p>'
        endif
    next i
    cBody += '    <hr />'
    cBody += '</body>'
    cBody += '</html>'
    
    u_fSendMail(cFrom,cTo,cCc,cBcc,cHeader,cBody)

return









