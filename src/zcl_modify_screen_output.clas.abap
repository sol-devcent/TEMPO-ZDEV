CLASS zcl_modify_screen_output DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    CLASS-METHODS modify_screen
      IMPORTING
        !iv_group     TYPE screen-group1
        !iv_active    TYPE screen-active    OPTIONAL
        !iv_input     TYPE screen-input     OPTIONAL
        !iv_invisible TYPE screen-invisible OPTIONAL
        !iv_length    TYPE screen-length    OPTIONAL .

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_modify_screen_output IMPLEMENTATION.
  METHOD modify_screen.
    LOOP AT screen.
      IF screen-group1 = iv_group.

        " Cek parameter active jika diisi
        IF iv_active IS SUPPLIED AND iv_active IS NOT INITIAL.
          screen-active = iv_active.
        ENDIF.

        " Cek parameter input jika diisi
        IF iv_input IS SUPPLIED AND iv_input IS NOT INITIAL.
          screen-input = iv_input.
        ENDIF.

        " Cek parameter invisible jika diisi
        IF iv_invisible IS SUPPLIED AND iv_invisible IS NOT INITIAL.
          screen-invisible = iv_invisible.
        ENDIF.

        " Cek parameter length jika diisi
        IF iv_length IS SUPPLIED AND iv_length IS NOT INITIAL.
          screen-length = iv_length.
        ENDIF.

        MODIFY screen.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
