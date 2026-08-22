#include "protheus.ch"

User Function MbExPlan()

Local oFWMsExcel
Local oExcel
Local cArquivo      := GetTempPath()+'planilha_teste_'+SUBSTR(Time(),1,2)+SUBSTR(Time(),4,2)+SUBSTR(Time(),7,2)+'.xml'
Local  CQUERY       := ""
Local aItens        := {}

/*If Empty(FunName())
    MsgRun("Preparando Ambiente","Dev" , { || RPCSetEnv( '01', '01', ,,,, {}) } ) 
EndIf*/

If !ApOleClient('MsExcel')
	MsgStop( 'MsExcel nao instalado')
	Return
EndIf   

//Criando o objeto que irá gerar o conteúdo do Excel
oFWMsExcel := FWMsExcelEx():New()

 //Aba 01
oFWMsExcel:AddworkSheet("Dados") //Não utilizar número junto com sinal de menos. Ex.: 1-
//Criando a Tabela
oFWMsExcel:AddTable("Dados","Valores na Planilha",.F.)
//Criando Colunas Codigo de formatação ( 1-General,2-Number,3-Monetário,4-DateTime )

//oFWExcel:AddColumn("Dados","Valores Na Pl",'Filial',2,1) 

oFWMsExcel:AddColumn("Dados","Valores na Planilha","Coluna 01",1,1) //1 = Modo Texto
oFWMsExcel:AddColumn("Dados","Valores na Planilha","Coluna 02",1,1) //1 = Modo Texto
oFWMsExcel:AddColumn("Dados","Valores na Planilha","Coluna 03",1,1) //1 = Modo Texto
oFWMsExcel:AddColumn("Dados","Valores na Planilha","Coluna 04",1,4) //1 = Modo Texto
oFWMsExcel:AddColumn("Dados","Valores na Planilha","Coluna 05",1,2,.T.) //1 = Modo Texto

//oFWMsExcel:AddColumn("Dados","Valores Por Natureza","Col2",2,2) //2 = Valor sem R$
lBackColor := .F.

oFWMsExcel:SetCelBold(.T.)
oFWMsExcel:SetCelFont('Arial')
oFWMsExcel:SetCelItalic(.T.)
oFWMsExcel:SetCelUnderLine(.T.)
oFWMsExcel:SetCelSizeFont(15)
oFWMsExcel:SetCelFrColor("#FFFFFF")
oFWMsExcel:SetCelBgColor("#000666")

For l := 1 to 10
    lBackColor := !lBackColor
    aItens    := {}
    AaDd(aItens, 'Dado Coluna 01')
    AaDd(aItens, 'Dado Coluna 02')
    AaDd(aItens, 'Dado Coluna 03')
    AaDd(aItens, dtoc(Date()))
    aAdd(aItens,l)
    oFWMsExcel:AddRow("Dados","Valores na Planilha",aItens)
    
Next l

//Ativando o arquivo e gerando o xml
oFWMsExcel:Activate()
oFWMsExcel:GetXMLFile(cArquivo)

//Abrindo o excel e abrindo o arquivo xml
oExcel := MsExcel():New()           //Abre uma nova conexão com Excel
oExcel:WorkBooks:Open(cArquivo)     //Abre uma planilha
oExcel:SetVisible(.T.)              //Visualiza a planilha
oExcel:Destroy()      

Return()
