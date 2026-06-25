*&---------------------------------------------------------------------*
*& Function Module Z_FICO016_BTE_1120
*&---------------------------------------------------------------------*
*& Description: BTE 1120 - Write PI Number to Accounting Document
*&---------------------------------------------------------------------*

FUNCTION Z_FICO016_BTE_1120.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(I_BKDF) TYPE BKDF OPTIONAL
*"  TABLES
*"      T_BKPF STRUCTURE BKPF
*"      T_BSEG STRUCTURE BSEG
*"      T_BKPFSUB STRUCTURE BKPF_SUBST
*"      T_BSEGSUB STRUCTURE BSEG_SUBST
*"      T_BSEC STRUCTURE BSEC OPTIONAL
*"----------------------------------------------------------------------

  DATA:
    lv_vbeln TYPE vbrk-vbeln,
    lv_aubel TYPE vbrk-aubel,
    lv_vgbel TYPE vbrk-vgbel,
    lv_bstkd TYPE vbkd-bstkd,
    lv_pi    TYPE zpiord,
    ls_bkpf  TYPE bkpf,
    ls_bseg  TYPE bseg.

*----------------------------------------------------------------------
* 1. Check if RV document (sales invoice)
*----------------------------------------------------------------------
  READ TABLE t_bkpf INTO ls_bkpf INDEX 1.
  IF sy-subrc <> 0 OR ls_bkpf-blart <> 'RV'.
    RETURN.
  ENDIF.

  TRY.
*----------------------------------------------------------------------
* 2. VF11 reversal: STBLG not empty - copy ZPIORD from original document
*----------------------------------------------------------------------
    IF ls_bkpf-stblg IS NOT INITIAL.
      SELECT SINGLE zpiord
        FROM bseg
        INTO lv_pi
       WHERE belnr = @ls_bkpf-stblg
         AND gjahr = @ls_bkpf-stblg+4(4).

      IF sy-subrc = 0 AND lv_pi IS NOT INITIAL.
        PERFORM write_zpiord_to_bsegsub TABLES t_bsegsub USING lv_pi.
      ENDIF.
      RETURN.
    ENDIF.

*----------------------------------------------------------------------
* 3. VF01 create: AWKEY -> VBRK-AUBEL -> VBKD
*----------------------------------------------------------------------
    lv_vbeln = ls_bkpf-awkey(10).

* Main path: get AUBEL from VBRK
    SELECT SINGLE aubel vgbel
      FROM vbrk
      INTO (@lv_aubel, @lv_vgbel)
     WHERE vbeln = @lv_vbeln.

    IF sy-subrc <> 0.
      PERFORM log_error USING lv_vbeln '' 'VBRK_ERR' '无法读取VBRK'.
      RETURN.
    ENDIF.

* Fallback path: AUBEL empty, use VGBEL to find SO via VBFA
    IF lv_aubel IS INITIAL AND lv_vgbel IS NOT INITIAL.
      SELECT SINGLE vbelv
        FROM vbfa
        INTO lv_aubel
       WHERE vbeln = @lv_vgbel
         AND vbtyp_v = 'C'. " Delivery document type
    ENDIF.

    IF lv_aubel IS INITIAL.
      PERFORM log_error USING lv_vbeln '' 'VBRK_ERR' '无法获取参考订单号'.
      RETURN.
    ENDIF.

*----------------------------------------------------------------------
* 4. Get PI number (BSTKD) from VBKD
*----------------------------------------------------------------------
    SELECT SINGLE bstkd
      FROM vbkd
      INTO lv_bstkd
     WHERE vbeln = @lv_aubel
       AND posnr = '000000'.

    IF sy-subrc <> 0 OR lv_bstkd IS INITIAL.
      PERFORM log_error USING lv_vbeln '' 'VBKD_EMPTY' 'VBKD-BSTKD为空'.
      RETURN.
    ENDIF.

*----------------------------------------------------------------------
* 5. Truncation protection
*----------------------------------------------------------------------
    IF strlen( lv_bstkd ) > 22.
      lv_pi = lv_bstkd(22).
      PERFORM log_truncation USING lv_bstkd lv_pi lv_vbeln.
    ELSE.
      lv_pi = lv_bstkd.
    ENDIF.

*----------------------------------------------------------------------
* 6. Write ZPIORD to T_BSEGSUB
*----------------------------------------------------------------------
    PERFORM write_zpiord_to_bsegsub TABLES t_bsegsub USING lv_pi.

  CATCH cx_root INTO DATA(lx_error).
    PERFORM log_error USING lv_vbeln '' 'BTE_ERROR' lx_error->get_text( ).
  ENDTRY.

ENDFUNCTION.

*&---------------------------------------------------------------------*
*& Form write_zpiord_to_bsegsub
*&---------------------------------------------------------------------*
*& Write PI number to BSEG_SUBST
*&----------------------------------------------------------------------
FORM write_zpiord_to_bsegsub TABLES pt_bsegsub STRUCTURE bsegsub
                          USING uv_pi TYPE zpiord.

  FIELD-SYMBOLS: <fs_bsegsub> TYPE bseg_subst.

  LOOP AT pt_bsegsub ASSIGNING <fs_bsegsub>.

* Customer line (KOART = 'D') - always write
    IF <fs_bsegsub>-koart = 'D'.
      <fs_bsegsub>-zpiord = uv_pi.
* Revenue line (KOART = 'S') - write if account starts with 4
    ELSEIF <fs_bsegsub>-koart = 'S'.
      IF <fs_bsegsub>-hkont(1) = '4'.
        <fs_bsegsub>-zpiord = uv_pi.
      ENDIF.
    ENDIF.

  ENDLOOP.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form log_error
*&---------------------------------------------------------------------*
*& Log error message
*&----------------------------------------------------------------------
FORM log_error USING uv_vbeln TYPE vbvbeln_vf
                   uv_pi TYPE any
                   uv_log_type TYPE any
                   uv_msg TYPE any.

  DATA: ls_log TYPE zfi016_log.

  ls_log-mandt = sy-mandt.
  ls_log-vbeln = uv_vbeln.
  ls_log-log_type = uv_log_type.
  ls_log-msgty = 'E'.
  ls_log-msgtxt = uv_msg.
  ls_log-erdat = sy-datum.
  ls_log-erzet = sy-uzeit.

  PERFORM get_next_log_id CHANGING ls_log-log_id.

  INSERT zfi016_log FROM ls_log.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form log_truncation
*&---------------------------------------------------------------------*
*& Log truncation information
*&----------------------------------------------------------------------
FORM log_truncation USING uv_orig_pi TYPE any
                          uv_trunc_pi TYPE any
                          uv_vbeln TYPE any.

  DATA: ls_log TYPE zfi016_log.

  ls_log-mandt = sy-mandt.
  ls_log-vbeln = uv_vbeln.
  ls_log-log_type = 'TRUNCATION'.
  ls_log-orig_pi = uv_orig_pi.
  ls_log-trunc_pi = uv_trunc_pi.
  ls_log-msgty = 'I'.
  ls_log-msgtxt = 'PI号被截断'.
  ls_log-erdat = sy-datum.
  ls_log-erzet = sy-uzeit.

  PERFORM get_next_log_id CHANGING ls_log-log_id.

  INSERT zfi016_log FROM ls_log.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form get_next_log_id
*&---------------------------------------------------------------------*
*& Get next log ID
*&----------------------------------------------------------------------
FORM get_next_log_id CHANGING cv_log_id TYPE num10.

  SELECT MAX( log_id )
    FROM zfi016_log
    INTO cv_log_id.

  IF sy-subrc = 0 AND cv_log_id IS NOT INITIAL.
    cv_log_id = cv_log_id + 1.
  ELSE.
    cv_log_id = 1.
  ENDIF.

ENDFORM.
