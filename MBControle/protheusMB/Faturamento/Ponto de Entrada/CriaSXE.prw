#include "protheus.ch"
#include "Topconn.ch"

#Define ENTER  Chr(10) + Chr (13) // SALTO DE LINHA (CARRIAGE RETURN + LINE FEED)

user function CRIASXE()

Local cNum      := NIL
Local aArea     := {}
//Local aArea2    := {}
Local cAlias    := paramixb[1]
Local cCpoSx8   := paramixb[2]
Local cAliasSx8 := paramixb[3]
//Local nOrdSX8   := paramixb[4]
//Local cUsa := "SB1"  // colocar os alias que irão permitir a execução do P.E.
LOCAL cQry      := ''
Local cAlias1   := ''


// Pedidos

if cEmpant = '01' .and. cFilAnt = '01' .and. cAlias = 'SC5' .and.  ! ( Empty(cAlias) .and. empty(cCpoSx8) .and. empty(cAliasSx8) )

    aArea   := getarea()

    cQry    := "SELECT MAX(C5_NUM) C5_NUM "+ENTER
    cQry    += "FROM SC5010 (NOLOCK) "+ENTER
    cQry    += "WHERE D_E_L_E_T_=' ' "+ENTER
    cQry    += "    AND C5_FILIAL = '01' "+ENTER
    cQry    += "    AND C5_NUM < '999999' "+ENTER

    cAlias1  := GetNextAlias()
    TcQuery cQry Alias (cAlias1) New

    cNum    := StrZero( Val( (cAlias1)->C5_NUM) + 1, TamSX3("C5_NUM")[1])

    (cAlias1)->(DbCloseArea())
    restarea(aArea)

end


// Clientes

if cEmpant = '01' .and. cFilAnt = '01' .and. cAlias = 'SA1' .and.  ! ( Empty(cAlias) .and. empty(cCpoSx8) .and. empty(cAliasSx8) )

    aArea   := getarea()

    cQry    := "SELECT TOP 1 A1_COD "
    cQry    += "FROM SA1010 (NOLOCK) "
    cQry    += "WHERE LEN( RTRIM( A1_COD)) = 6 "
    cQry    += "    AND A1_COD <'200882' "
    cQry    += "    AND A1_COD <> '050004' "
    cQry    += "    AND D_E_L_E_T_ = ' '"
    cQry    += "ORDER BY A1_FILIAL, A1_COD DESC"

    cAlias1  := GetNextAlias()
    TcQuery cQry Alias (cAlias1) New

    cNum    := StrZero( Val( (cAlias1)->A1_COD) + 1, TamSX3("A1_COD")[1])

    (cAlias1)->(DbCloseArea())
    restarea(aArea)

Endif

// Fornecedors

if cEmpant = '01' .and. cFilAnt = '01' .and. cAlias = 'SA2' .and.  ! ( Empty(cAlias) .and. empty(cCpoSx8) .and. empty(cAliasSx8) )

    aArea   := getarea()

    cQry    := "SELECT TOP 1 A2_COD "
    cQry    += "FROM SA2010 (NOLOCK) "
    cQry    += "WHERE LEN( RTRIM( A2_COD)) = 6 "
    cQry    += "    AND A2_COD < '999999' "
    cQry    += "    AND D_E_L_E_T_ = ' '"
    cQry    += "ORDER BY A2_FILIAL, A2_COD DESC"

    cAlias1  := GetNextAlias()
    TcQuery cQry Alias (cAlias1) New

    cNum    := StrZero( Val( (cAlias1)->A2_COD) + 1, TamSX3("A2_COD")[1])

    (cAlias1)->(DbCloseArea())
    restarea(aArea)

EndIf


/*
//if cAlias $ cUsa .and.  ! ( Empty(cAlias) .and. empty(cCpoSx8) .and. empty(cAliasSx8) )
if cAlias = 'SB1' .and.  ! ( Empty(cAlias) .and. empty(cCpoSx8) .and. empty(cAliasSx8) )

    aArea   := getarea()

    cQry    := "SELECT MAX(B1_COD) B1_COD "+ENTER
    cQry    += "FROM SB1010 (NOLOCK) "+ENTER
    cQry    += "WHERE D_E_L_E_T_=' ' "+ENTER
    cQry    += "    AND B1_TIPO='ME' "+ENTER
    cQry    += "    AND B1_COD NOT IN ('45789          ') "+ENTER
    cQry    += "    AND LEN(RTRIM(B1_COD)) = (SELECT MAX(LEN(RTRIM(B1_COD))) "+ENTER
    cQry    += "    FROM SB1010 (NOLOCK) "+ENTER
    cQry    += "    WHERE B1_TIPO='ME' "+ENTER
    cQry    += "        AND B1_COD NOT IN ('204010         ','45789          ')"+ENTER
    cQry    += "        AND D_E_L_E_T_=' ') "+ENTER

    cAlias1  := GetNextAlias()
    TcQuery cQry Alias (cAlias1) New

    cNum    := AllTrim( Str( Val( (cAlias1)->B1_COD) + 1))

    (cAlias1)->(DbCloseArea())
    restarea(aArea)

end

if cAlias = 'SA2' .and.  ! ( Empty(cAlias) .and. empty(cCpoSx8) .and. empty(cAliasSx8) )

    aArea   := getarea()

    cQry    := "SELECT MAX(A2_COD) A2_COD "+ENTER
    cQry    += "FROM SA2010 (NOLOCK) "+ENTER
    cQry    += "WHERE D_E_L_E_T_=' ' "+ENTER
    cQry    += "    AND LEN(RTRIM(A2_COD)) = 6 "+ENTER
    
    cAlias1  := GetNextAlias()
    TcQuery cQry Alias (cAlias1) New

    cNum    := Soma1( (cAlias1)->A2_COD)

    (cAlias1)->(DbCloseArea())
    restarea(aArea)

end

if cAlias = 'ZZZ' .and.  ! ( Empty(cAlias) .and. empty(cCpoSx8) .and. empty(cAliasSx8) )

    //qout(cAlias + "-" + cCpoSx8 + "-" + cAliasSx8 + "-" + str(nOrdSX8))
    dbselectarea(cAlias)
    aArea2 := getarea()
    dbsetorder(nOrdSX8)
    //dbseek(xfilial()+"Z")
    dbseek(xfilial() + Replicate('9', TamSX3['B1_COD'][1]))
    dbskip(-1)
    cNum := &(cCpoSx8)
    cnum := soma1(cNum)	// fazer o tratamento aqui para a numeracao
    MsgGet2( "Indique o numero correto para a tabela:" + calias, "Campo:"+cCposx8, @cNum, , , )
    restarea(aArea2)
    restarea(aArea)

end
*/

return cNum

User Function TestaSXE()

Local cNumero := ""

MsgRun("Preparando Ambiente","Importação de Clientes MB." , { || RPCSetEnv( '01', '01', ,,,, {}) } )

cNumero := GetSXeNUM("SC5",'C5_NUM')

MsgInfo(cNumero)

Return()
