FUNCTION-POOL ZDGFI.                        "MESSAGE-ID ..

DATA: gt_bdcdata TYPE STANDARD TABLE OF bdcdata,
      wa_bdcdata TYPE bdcdata,
      gt_messtab TYPE STANDARD TABLE OF bdcmsgcoll,
      wa_messtab TYPE bdcmsgcoll,
      gv_mode    TYPE char1.

*INCLUDE LZDGFIUZZ.
