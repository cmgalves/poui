USE [ERPPROD]
GO

/****** Object:  StoredProcedure [dbo].[pcpExportaOpPCF]    Script Date: 14/05/2026 06:13:57 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

ALTER PROCEDURE [dbo].[pcpExportaOpPCF] as  
INSERT INTO   
 PCF_INTEG.dbo.TBLInWOComplete   
 (  
 WoCode,ProductCode,WOSituation,WoTypeCode,DtIssue,DtDue,DtPlanStart,DtPlanEnd,TotalQty,Status,WODetCode,   
 WODetName,SetUpTime,SetUpTimeFormat,StdSpeedFormat,StdSpeed,WODetStatus,ManagerGrpCode,ResourceCode,Qty,  
 Unit1Factor, Unit1Code,DefaultOrigin,DefaultType,PlanType,ReportTrigger,DisablePrint,BaseQty,  
 FlgQCInspection,WODetFlgEnable,Integrated)  
  
SELECT   
 C2_NUM+C2_ITEM+C2_SEQUEN, C2_PRODUTO,'-10','-10', C2_EMISSAO, C2_DATPRF, C2_DATPRI, C2_DATPRF, C2_QUANT, '20',   
 G2_OPERAC, G2_DESCRI, G2_SETUP*3600,'2','3', G2_LOTEPAD/(G2_TEMPAD*3600), '20', H1_ZZSETOR, G2_RECURSO, C2_QUANT, H4_ZZCAV, C2_UM, B1_ZZOPADV,'2','2','1','1','1','0','0','0'  
FROM   
 SC2010 A INNER JOIN  
 SG2010 B ON  
 C2_PRODUTO = G2_PRODUTO INNER JOIN  
 SH4010 C ON   
 G2_FERRAM = H4_CODIGO INNER JOIN  
 SH1010 D ON  
 G2_RECURSO = H1_CODIGO INNER JOIN  
 SB1010 E ON  
 C2_PRODUTO = B1_COD  
WHERE  
 C2_ZZSTAT = '' AND  
 C2_FILIAL = '01' AND  
 G2_FILIAL = '01' AND  
 H4_FILIAL = '01' AND  
 H1_FILIAL = '01' AND  
 B1_FILIAL = '01' AND  
 A.D_E_L_E_T_ = '' AND  
 B.D_E_L_E_T_ = '' AND  
 C.D_E_L_E_T_ = '' AND  
 D.D_E_L_E_T_ = '' AND  
 E.D_E_L_E_T_ = '' AND  
 C2_EMISSAO >= '20230101' AND  
 --B1_TIPO = 'PI' AND  
 NOT EXISTS  
 (  
  SELECT  
   WoCode,ProductCode  
  FROM   
   PCF_INTEG.dbo.TBLInWOComplete  
  WHERE  
   WoCode COLLATE Latin1_General_BIN = C2_NUM+C2_ITEM+C2_SEQUEN AND  
   ProductCode COLLATE Latin1_General_BIN = C2_PRODUTO  
 )  
  
GO


