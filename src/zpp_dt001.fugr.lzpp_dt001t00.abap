*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZPP_DT001.......................................*
DATA:  BEGIN OF STATUS_ZPP_DT001                     .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZPP_DT001                     .
CONTROLS: TCTRL_ZPP_DT001
            TYPE TABLEVIEW USING SCREEN '1020'.
*.........table declarations:.................................*
TABLES: *ZPP_DT001                     .
TABLES: ZPP_DT001                      .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
