*&---------------------------------------------------------------------*
*&  Include           LZDGFIUZZ
**&---------------------------------------------------------------------*

FORM f_bdc_dynpro USING p_program
                        p_dynpro.

  CLEAR wa_bdcdata.
  wa_bdcdata-program  = p_program.
  wa_bdcdata-dynpro   = p_dynpro.
  wa_bdcdata-dynbegin = 'X'.
  APPEND wa_bdcdata TO gt_bdcdata.

ENDFORM.


FORM f_bdc_field USING p_fnam
                       p_fval.

  IF NOT p_fval IS INITIAL.
    CLEAR wa_bdcdata.
    wa_bdcdata-fnam = p_fnam.
    wa_bdcdata-fval = p_fval.
    APPEND wa_bdcdata TO gt_bdcdata.
  ENDIF.

ENDFORM.
