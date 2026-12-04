FUNCTION ZTXW_TEXTNOTE_EDIT.
*"--------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     REFERENCE(EDIT_MODE) TYPE  C DEFAULT 'X'
*"  TABLES
*"      T_TXWNOTE STRUCTURE  TXW_NOTE
*"--------------------------------------------------------------------

* Put all of the functionality of the call screen in here
      textnote_itxw_note[] = t_txwnote[].
      textnote_edit_mode = edit_mode.

*      EDITOR-CALL FOR itxw_note TITLE text-011.
      CALL SCREEN '0205' STARTING AT 05 05 ENDING AT 120 24.

      if textnote_edit_mode = 'X'.
        t_txwnote[] = textnote_itxw_note[].
      endif.
ENDFUNCTION.
