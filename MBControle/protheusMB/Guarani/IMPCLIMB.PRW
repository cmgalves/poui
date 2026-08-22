#Include "Protheus.ch"

#define  xcR	Char(13) + Char(10)

User Function AFVImpCli()

RPCSetEnv( '01' , '01', ,,,, {})
Conout('[IMPCLIMB] Iniciando Rotina')
Private cAlias 
ArqTrab()

While !(calias)->(Eof())

    GrvZa1()

    dbSelectArea('SA1')
    dbSetOrder(3)
    If !dbSeek(xFilial('SA1')+Trim((calias)->CGCCPF))
        
        Conout('[IMPCLIMB] Iniciando Importação de cliente '+(cAlias)->CODGUARANI)
        cRaiz := SubStr((calias)->CGCCPF,1,8)

        //Verifica se já existe "raiz" do cnpj. (Grupo)
	    cAliasGrp := GetNextAlias()
	    cQry := "SELECT ISNULL(MAX(A1_LOJA),'00') LOJA "
	    cQry += "FROM "+RetSqlname('SA1')+" SA1 "
	    cQry += "WHERE SA1.A1_FILIAL = '"+xFilial('SA1')+"' "
	    cQry += "AND SUBSTRING(SA1.A1_CGC,1,8) = '"+cRaiz+"' "
	    cQry += "AND SA1.D_E_L_E_T_ = ' ' "
	    dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQry),caliasGrp,.T.,.T.)

	    If (caliasGrp)->LOJA > '00'

            Conout('[IMPCLIMB] Encontrado Grupo')    
            cAliasCod := GetNextAlias()
	        cQry := "SELECT ISNULL(MAX(A1_COD),0) COD "
	        cQry += "FROM "+RetSqlname('SA1')+" SA1 "
	        cQry += "WHERE SA1.A1_FILIAL = '"+xFilial('SA1')+"' "
	        cQry += "AND SUBSTRING(SA1.A1_CGC,1,8) = '"+cRaiz+"' "
	        cQry += "AND SA1.D_E_L_E_T_ = ' ' "
	        dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQry),caliasCOD,.T.,.T.)

            If cRaiz := SubStr((calias)->CGCCPF,1,8) == '76430438'
                cCodCli := '027465'
            Else
            cCodCli := (cAliasCod)->COD
            EndIf
            
            nLjCli := Val((caliasGrp)->LOJA)
            cLjCli := Soma1((caliasGrp)->LOJA)
            //cLjCli := StrZero(nLjCli,2)
            (cAliasGrp)->(dbCloseArea())
            (cAliasCod)->(dbCloseArea())
            Conout('[IMPCLIMB] Importando Grupo de Clientes '+cCodCli+'/'+cLjCli)

	    Else
		    cCodcli := GETSXENUM("SA1", "A1_COD")
            ConfirmSX8()
		    cLjcli := '01'
            Conout('[IMPCLIMB] Importando Cliente Novo '+cCodCli)
        EndIf

        //Gravacao SA1
        RecLock('SA1',.T.)

        A1_LOJA := cLjCli
        A1_COD := cCodCli
        A1_NOME := (cAlias)->NOME
        A1_PESSOA := (calias)->PESSOA
        A1_NREDUZ := (cAlias)->FANTASIA
        A1_XCLIS_N := 'S'
        A1_END := trim((calias)->ENDERECO)+', '+(cAlias)->NUMERO 
        A1_TIPO := (cAlias)->TIPOCLI
		A1_EST := (calias)->EST
        A1_PAIS := (cAlias)->PAIS
        A1_CODPAIS := '01058'
        A1_ZZGENER := '1'
        A1_COD_MUN := (calias)->CODMUN
        A1_MUN := (cAlias)->CIDADE
        A1_BAIRRO := (cAlias)->BAIRRO
		A1_CEP := Replace((calias)->CEP,'-','')
        A1_COMPLEM := (cAlias)->COMPLEMENTO
        A1_CGC := (cAlias)->CGCCPF
        A1_INSCR := (cAlias)->INsCR
        A1_NATUREZ := 'REC.RBV001'
        A1_BCO1 := '001'
        A1_EMAIL := (cAlias)->EMAIL
		A1_ZZMAIL2 := (calias)->EMAILNF
        A1_DDD := (cAlias)->DDD
        A1_TEL := (calias)->TEL
        A1_VEND := (cAlias)->RC
        A1_ZZTPBOL := '2'
        A1_ZZTXBOL := '2'
		A1_CONTRIB := '1'
        A1_SIMPNAC := '2'
        A1_ZZSITLL := '001'  
        A1_ZZOBS := (cAlias)->OBSGERAL
        A1_CALCSUF :=  'N'
        A1_TPESSOA :='CI'
		A1_FOMEZER := '2'
        A1_MSBLQL := '2'
        A1_XTPCFRE := '3'
        A1_HRCAD := Time()
        A1_DTCAD := Date()
        A1_XCODGUA := (cAlias)->CODGUARANI
        A1_ZZPERFI := (CALIAS)->RAMO
        A1_XCODGUA := (calias)->CODGUARANI
        /*A1_XPREDIO :=
        A1_XREDE, 
		A1_XQTLOJA,
        A1_XCHOUTS,
        A1_XQTFUNC*/
        A1_XTPCFRE := '3'
        A1_XPRXMEN := 4
        A1_XSITCLI := 'LEAD'
        A1_DTCAD := stod((cAlias)->DTCAD)
        Msunlock('SA1')
        dbSelectArea('ZA1')
        dbSetOrder(3)
        If dbSeek(xFilial('ZA1')+SA1->A1_CGC)
            RecLock('ZA1',.F.)
            Replace ZA1->ZA1_CODERP WITH SA1->A1_COD+SA1->A1_LOJA
            ZA1->ZA1_STATUS := "2"
            Conout('[IMPCLIMB] Atualizado Status do cliente')
        EndIf

    Else
        //Cliente encontrado ja cadastrado...
        dbSelectArea('ZA1')
        dbSetOrder(3)
        If dbSeek(xFilial('ZA1')+SA1->A1_CGC)
            RecLock('ZA1',.F.)
            ZA1->ZA1_LOGIMP := "CLIENTE JA EXISTENTE NO CODIGO: "+SA1->A1_COD+SA1->A1_LOJA+" "+SA1->A1_NOME
            ZA1->ZA1_STATUS := "2"
            MsUnlock('ZA1')
            Conout("[IMPCLIMB] CLIENTE JA EXISTENTE NO CODIGO: "+SA1->A1_COD+SA1->A1_LOJA+" "+SA1->A1_NOME)
        EndIf
	EndIf

    (calias)->(dbSkip())

Enddo
Conout("[IMPCLIMB] Finalizada Rotina de importacao de clientes")

Return()


Static function arqTrab()
 
Local cquery := ""
cQuery += "SELECT DISTINCT "
cQuery += "                  A.CLI_CODIGOCLIENTE AS CODGUARANI, RTRIM(REPLACE(REPLACE(REPLACE(REPLACE(A.CLI_RAZAOSOCIAL, '''', ''), '&', 'E'), '', ''), 'Á', 'A')) AS NOME, 'J' AS PESSOA, "
cQuery += "                  RTRIM(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(A.CLI_NOMEFANTASIA, '`', ''), '''', ''), '&', 'E'), '', ''), 'Á', 'A')) AS FANTASIA, RTRIM(A.CLI_ENDERECO) AS ENDERECO, A.CLI_NUMERO AS NUMERO, B.CC2_CODMUN AS CODMUN, "
cQuery += "                  B.CC2_MUN AS CIDADE, B.CC2_XNUMUF AS CODEST, B.CC2_EST AS EST, CASE WHEN CC2_EST <> 'EX' THEN '105' ELSE '' END AS PAIS, CASE WHEN CC2_EST <> 'EX' THEN '1' ELSE '2' END AS PAISORIGEM, LEFT(A.CLI_BAIRRO, 30) "
cQuery += "                  AS BAIRRO, A.CLI_CEP AS CEP, LEFT(A.CLI_COMPLEMENTO, 50) AS COMPLEMENTO, RTRIM(CONVERT(VARCHAR(20), REPLACE(REPLACE(REPLACE(A.CLI_CGCCPF, '.', ''), '/', ''), '-', ''))) AS CGCCPF, "
cQuery += "                  CASE WHEN CLI_PESSOA = 'F' THEN 'ISENTO' ELSE CASE WHEN CLI_INSCRESTADUAL IN ('isento', 'isenta') THEN 'ISENTO' ELSE CLI_INSCRESTADUAL END END AS INSCR, substring(CLI_DATACADASTRO,7,4)+SUBSTRING(CLI_DATACADASTRO,4,2)+SUBSTRING(CLI_DATACADASTRO,1,2) DTCAD,"
cQuery += "                  CASE WHEN CLI_INSCRESTADUAL = '' THEN '1' ELSE '2' END AS CONTNAC, LEFT(RTRIM(A.CLI_EMAIL), 256) AS EMAIL, rtrim(CLI_EMAILNF)EMAILNF, '0' + LEFT(REPLACE(REPLACE(A.CLI_TELEFONE, '(', ''), ')', ''), 2) AS DDD, "
cQuery += "                  RIGHT(REPLACE(REPLACE(REPLACE(A.CLI_TELEFONE, '(', ''), ')', ''), '-', ''), 9) AS TEL, A.CLI_REPRESENTANTE, A.CLI_REPRESENTANTE AS RC, A.CLI_CODREGIAO AS REGIAO, A.CLI_CODRAMO AS RAMO, 'R' AS TIPOCLI, "
cQuery += "                  LEFT(RTRIM(A.CLI_TRANSPORTADORA), 6) AS TRANSP, A.CLI_OBSGERAL AS OBSGERAL, A.CLI_PREDIOPROPRIO AS PREDIO, A.CLI_POSSUIREDE AS REDE, A.CLI_NUMEROLOJAS AS LOJAS, "
cQuery += "                  A.CLI_NUMEROCHECKOUTS AS XCOUTS, A.CLI_QTDEFUNCIONARIOS AS FUNCS "
cQuery += "				  FROM AND_CLIENTES AS A INNER JOIN "
cQuery += "                  CC2010 AS B ON B.CC2_CODMUN = SUBSTRING(RTRIM(CONVERT(VARCHAR(10), A.CLI_CODIGOMUNICIPIO)), 3, 5) AND B.CC2_XNUMUF = SUBSTRING(RTRIM(CONVERT(VARCHAR(10), A.CLI_CODIGOMUNICIPIO)), 1, 2) AND  "
cQuery += "                  B.D_E_L_E_T_ = '' AND B.CC2_FILIAL = '' "
//cQuery += "				  AND A.CLI_CGCCPF='15.459.259/0001-72' "
cQuery += "                   AND A.CLI_IMPORTADO = 'N' "


FWMsgRun(, {|| cAlias := MpSysOpenQuery(cQuery) }, "Integração de Clientes AFV Guarani", "Consultando Dados para Integração...")

return()


Static Function GrvZA1()

dbSelectArea('ZA1')
dbSetOrder(1)

If !dbseek(xFilial('ZA1')+Trim((calias)->CODGUARANI))
    Conout("[IMPCLIMB] Criando registro ZA1 "+Trim((calias)->CODGUARANI))
    RecLock('ZA1',.T.)
    Replace ZA1->ZA1_FILIAL With xFilial('ZA1')
    Replace ZA1->ZA1_CODGRN With Trim((calias)->CODGUARANI)
    Replace ZA1->ZA1_NOME With (cAlias)->NOME
    Replace ZA1->ZA1_NREDUZ With (cAlias)->FANTASIA
    Replace ZA1->ZA1_ENDERE With (cAlias)->ENDERECO
    Replace ZA1->ZA1_NUMERO With (calias)->NUMERO
    Replace ZA1->ZA1_COMPLE With (calias)->COMPLEMENTO
    Replace ZA1->ZA1_EST With (cAlias)->EST
    Replace ZA1->ZA1_CODMUN With (cAlias)->CODMUN
    Replace ZA1->ZA1_CIDADE With (cAlias)->CIDADE
    Replace ZA1->ZA1_PAIS With (cAlias)->PAIS
    Replace ZA1->ZA1_CEP With (cAlias)->CEP
    Replace ZA1->ZA1_PESSOA With (calias)->PESSOA
    Replace ZA1->ZA1_TIPO With (calias)->TIPOCLI
    Replace ZA1->ZA1_BAIRRO With (cAlias)->BAIRRO
    Replace ZA1->ZA1_CGC With Trim((cAlias)->CGCCPF)
    Replace ZA1->ZA1_INSCRI With (calias)->INSCR
    Replace ZA1->ZA1_EMAIL With (calias)->EMAIL
    Replace ZA1->ZA1_MAILNF With (calias)->EMAILNF
    Replace ZA1->ZA1_DDD With (calias)->DDD
    Replace ZA1->ZA1_TEL With AllTrim((calias)->TEL)
    Replace ZA1->ZA1_RC With AllTrim((calias)->RC)
    Replace ZA1->ZA1_REGIAO With (cAlias)->REGIAO
    Replace ZA1->ZA1_TRANSP With (calias)->TRANSP
    Replace ZA1->ZA1_OBS With (cAlias)->OBSGERAL
    Replace ZA1->ZA1_PREDIO With (cAlias)->PREDIO
    Replace ZA1->ZA1_REDE With (cAlias)->REDE
    Replace ZA1->ZA1_LOJAS With AllTrim(STR((cAlias)->LOJAS))
    Replace ZA1->ZA1_FUNCS With AllTrim(Str((cAlias)->FUNCS))
    Replace ZA1->ZA1_DTREC With stod((cAlias)->DTCAD)
    Replace ZA1->ZA1_STATUS With "0"
    MsUnlock('ZA1')
EndIf
cUpd := "UPDATE AND_CLIENTES SET CLI_IMPORTADO = 'S' WHERE CLI_CODIGOCLIENTE = '"+(cAlias)->CODGUARANI+"'
TCSQLEXEC(cUpd)
Conout("[IMPCLIMB] Finalizado Registro ZA1 " + (cAlias)->CODGUARANI )
Return()
