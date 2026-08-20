exec sp_ajuste_custo_fechamento '20251231', '01', 0.10;




SELECT
    B9_FILIAL, B9_LOCAL, B9_COD, B9_QINI, B9_VINI1, B9_QINI * CUSTO, B9_VINI1 * 1.10,
    B9_QINI * CUSTO-B9_VINI1 * 1.10
FROM
    SB9010 A INNER JOIN CUSTOMB B ON 1 = 1
        AND A.B9_COD = B.COD
WHERE 1 = 1
    AND D_E_L_E_T_ = ' '
    AND B9_DATA = '20251231'
    AND B9_QINI * CUSTO > B9_VINI1 * 1.10
    AND B9_FILIAL = '01';


SELECT *
FROM SF5010
WHERE D_E_L_E_T_ = ' '
    AND F5_FILIAL = '01'
ORDER BY 2;



SELECT *
FROM SD3010
WHERE D_E_L_E_T_ = ' ' AND D3_DOC = 'AJU251231';


select *
from SB9010
where D_E_L_E_T_ = ' '
    and B9_DATA = '20251231'
    and B9_QINI = 0
    AND B9_VINI1 > 0
    and B9_FILIAL = '01';

UPDATE SB9010 SET B9_VINI1 = 0
    where D_E_L_E_T_ = ' '
    and B9_DATA = '20251231'
    and B9_QINI = 0
    -- and B9_QINI < 0 
    AND B9_VINI1 > 0
    and B9_FILIAL = '01';