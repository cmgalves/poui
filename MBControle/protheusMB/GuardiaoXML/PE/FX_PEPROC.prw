#Include 'Protheus.ch'
#Include 'RwMake.ch'
#Include 'TbiConn.ch'
#Include 'Fileio.ch'
#Include 'Totvs.ch'
#Include 'Topconn.ch'
#Include 'Fwbrowse.ch'
#INCLUDE "XMLXFUN.CH"
#INCLUDE 'FWMVCDEF.CH'

/***********************************************************************************
|----------------------------------------------------------------------------------|
|* Programa   | FX_PEPROC                                       Data | 17/02/2023 *|
|----------------------------------------------------------------------------------|
|* Autor      | Tree Space Evolução em negócios                                   *|
|----------------------------------------------------------------------------------|
|* Utilização | Campos adicionais na gravação do schedule, antes de determinar     | 
|* o tipo do XML                                                                  *|
|----------------------------------------------------------------------------------|
|* Descricao  | Projeto RepositorioDFe - Guardião XML - Protheus                  *|
|*            |                                                                   *|
|----------------------------------------------------------------------------------|
***********************************************************************************/

user function FX_PEPROC()

	Private cPrefix := SuperGetMV("FXT_PREFIX",.T.,"ZX") //gera log no schedule
	Private _cZX1   := cPrefix+"1"

    DbSelectArea(_cZX1)
	(_cZX1)->(DbSetOrder(6))
    if (_cZX1)->(MsSeek(xFilial(_cZX1) + (_cZX1)->&(_cZX1+"_FILE")))
        RecLock(_cZX1,.F.)
	    (_cZX1)->&(_cZX1+"_XML") := cbuffer
	    MsUnLock()
    endif

return
