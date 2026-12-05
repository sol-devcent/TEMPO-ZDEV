*&---------------------------------------------------------------------*
*&  Include           ZF_POST_TREX_ECOMTOP
*&---------------------------------------------------------------------*
TABLES: sscrfields,mast.

*TYPES BEGIN OF ty_hdr.
*INCLUDE TYPE zcl_amdp_bom_explosion=>ty_header.
*TYPES : expand   TYPE char1.
**        chkbx(1).
*TYPES END OF ty_hdr.
*
*TYPES BEGIN OF ty_itm.
*INCLUDE TYPE zcl_amdp_bom_explosion=>ty_detail.
*TYPES END OF ty_itm.

DATA: gt_hdr TYPE zcl_amdp_bom_explosion=>tt_header,
      gt_itm TYPE zcl_amdp_bom_explosion=>tt_detail,
      gv_func_text TYPE char20.

*- ALV hierarchical Declarations
DATA:
*- Main class used to create the hierarchical-sequential list
  gr_selections  TYPE REF TO cl_salv_selections,
  gt_hierseq     TYPE REF TO cl_salv_hierseq_table,
  gt_layout      TYPE REF TO cl_salv_layout,
  gt_top_content TYPE REF TO cl_salv_form_element,
  gt_display     TYPE REF TO cl_salv_display_settings,
  key            TYPE salv_s_layout_key,

*- To add functions to the application toolbar
  gt_functions   TYPE REF TO cl_salv_functions_list,
  gt_print       TYPE REF TO cl_salv_print,
  gt_level       TYPE REF TO cl_salv_hierseq_level,
  gt_column      TYPE REF TO cl_salv_column_hierseq,
  gt_columns     TYPE REF TO cl_salv_columns_hierseq,
  gt_events      TYPE REF TO cl_salv_events_hierseq,
  gr_level       TYPE REF TO cl_salv_hierseq_level.
