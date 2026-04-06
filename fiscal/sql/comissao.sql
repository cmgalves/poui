--ALTER view [dbo].[PORTALCOMISSAOVENDEDOR] as
SELECT
    E3_FILIAL, E3_DATA, A3_CODUSR, A2_COD, A2_LOJA, A2_NOME, 
    MIN(E3_VENCTO) E3_VENCMI, MAX(E3_VENCTO) E3_VENCMA, 
    SUM(E3_BASE) E3_BASE, SUM(E3_COMIS) E3_COMIS, 
    E3_XNUMMED, E3_XCD
FROM 
    SDBP12..SE3010 A INNER JOIN 
    SDBP12..SA3010 B ON 
    A3_COD = E3_VEND 
    AND A3_TIPO IN ('E','I') INNER JOIN 
    SDBP12..SA2010 C ON 
    A3_FORNECE = A2_COD 
    AND A3_LOJA = A2_LOJA 
    AND A3_TIPO IN ('E','I') 
WHERE  
    1 = 1
    AND A.D_E_L_E_T_ = '' 
    AND B.D_E_L_E_T_ = ''
GROUP BY 
    E3_FILIAL, E3_DATA, A3_CODUSR, A2_COD, A2_LOJA,
    A3_LOJA, A2_NOME, E3_XNUMMED, E3_XCD

/*

SELECT * FROM PORTALCOMISSAOVENDEDOR WHERE A3_CODUSR = '000181'


use SDBP12
GO

				cQuery += xcR + 	" SELECT TOP 12 E3_DATA as PAGAMENTO, "
				cQuery += xcR + 	"		A3_CODUSR as USUARIO, "
				cQuery += xcR + 	"		A3_FORNECE as FORNECEDOR, "
				cQuery += xcR + 	"		A3_LOJA as LOJA, "
				cQuery += xcR + 	" 		MIN(E3_VENCTO) as PERINI, " 
				cQuery += xcR + 	"		Max(E3_VENCTO) as PERFIM, " 
				cQuery += xcR + 	"		sum(E3_BASE) as BASE, " 
				cQuery += xcR + 	"		sum(E3_COMIS) as COMISSAO, "
				cQuery += xcR + 	"		E3_XNUMMED as PEDIDO, " 
				cQuery += xcR + 	"		E3_XCD as NOTA "
				cQuery += xcR + 	" FROM 	SE3010 as SE3 "   
				cQuery += xcR + 	" INNER JOIN SA3010 as SA3 on SA3.D_E_L_E_T_='' and A3_COD=E3_VEND and A3_TIPO in ('E','I') and A3_CODUSR='"+cUser+"'"
				cQuery += xcR + 	" WHERE  SE3.D_E_L_E_T_='' "				 
				cQuery += xcR + 	" GROUP BY E3_DATA,A3_CODUSR,A3_FORNECE,A3_LOJA,E3_XNUMMED,E3_XCD "
				cQuery += xcR + 	" ORDER BY E3_DATA desc "

*/


GO
