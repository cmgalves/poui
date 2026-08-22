
User function MT110FIL()

local AAREA := GETAREA()
local CFILTRO := ""
local CUSER := RETCODUSR()
DBSELECTAREA("SAI")
DBSETORDER(2)
DBSEEK(XFILIAL("SAI")+CUSER)
if (SAI->AI_XAPROV=="1") .or. (CUSER=="000211")
    dbselectarea("DBK")
    DbSetorder(1)
    if DBSEEK(XFILIAL("DBK")+CUSER)
        while DBK->DBK_FILIAL+DBK->DBK_USER==XFILIAL("DBK")+CUSER
            CFILTRO += "C1_EC05DB = '"+DBK->DBK_EC05DB+"' .or. "
            DBSKIP()
        end
    endif
endif

CFILTRO += "C1_USER = "+CUSER+" "
RESTAREA(AAREA)
return CFILTRO













































