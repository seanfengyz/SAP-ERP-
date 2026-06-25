*&---------------------------------------------------------------------*
*& Function Module Z_FICO016_BTE_1120
*&---------------------------------------------------------------------*
*& 功能说明：销售发票过账时自动写入PI号到会计凭证
*& BTE事件：00001120 - DOCUMENT POSTING: EXIT BEFORE POSTING
*&---------------------------------------------------------------------*
FUNCTION Z_FICO016_BTE_1120.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(I_BKDF) TYPE  BKDF OPTIONAL
*"  TABLES
*"      T_BKPF STRUCTURE  BKPF
*"      T_BSEG STRUCTURE  BSEG
*"      T_BKPFSUB STRUCTURE  BKPF_SUBST
*"      T_BSEGSUB STRUCTURE  BSEG_SUBST
*"      T_BSEC STRUCTURE  BSEC OPTIONAL
*"----------------------------------------------------------------------

  DATA:
    ls_bkpf      TYPE bkpf,
    ls_bseg      TYPE bseg,
    ls_bsegsub   TYPE bseg_subst,
    lv_vbeln     TYPE vbrk-vbeln,
    lv_aubel     TYPE vbrk-aubel,
    lv_vgbel     TYPE vbrk-vgbel,
    lv_bstkd     TYPE vbkd-bstkd,
    lv_pi        TYPE zpiord,
    lv_orig_pi   TYPE char35,
    lv_msg       TYPE char200.

  FIELD-SYMBOLS:
    <fs_bsegsub> TYPE bseg_subst.

*----------------------------------------------------------------------*
* 1. 检查凭证类型
*----------------------------------------------------------------------*
  READ TABLE t_bkpf INTO ls_bkpf INDEX 1.
  IF sy-subrc <> 0.
    RETURN.
  ENDIF.

  " 仅处理销售发票（凭证类型 RV）
  IF ls_bkpf-blart <> 'RV'.
    RETURN.
  ENDIF.

*----------------------------------------------------------------------*
* 2. VF11冲销场景：从原凭证复制PI号
*----------------------------------------------------------------------*
  IF ls_bkpf-stblg IS NOT INITIAL.
    PERFORM get_pi_from_original USING ls_bkpf-stblg
                                       ls_bkpf-stblg+4(4)
                                CHANGING lv_pi.

    IF lv_pi IS NOT INITIAL.
      PERFORM write_pi_to_bsegsub TABLES t_bsegsub
                                   USING lv_pi.
    ENDIF.

    RETURN.
  ENDIF.

*----------------------------------------------------------------------*
* 3. VF01创建场景：从VBKD获取PI号
*----------------------------------------------------------------------*
  " 从AWKEY获取发票号（前10位）
  lv_vbeln = ls_bkpf-awkey(10).

  " 查询VBRK获取销售订单号
  SELECT SINGLE aubel vgbel
    FROM vbrk
    INTO (@lv_aubel, @lv_vgbel)
   WHERE vbeln = @lv_vbeln.

  IF sy-subrc <> 0.
    PERFORM log_error USING lv_vbeln
                            'VBRK_ERR'
                            '无法读取VBRK表'.
    RETURN.
  ENDIF.

  " 如果AUBEL为空，尝试通过VGBEL（交货单）查找
  IF lv_aubel IS INITIAL AND lv_vgbel IS NOT INITIAL.
    PERFORM get_sales_order_from_delivery USING lv_vgbel
                                         CHANGING lv_aubel.
  ENDIF.

  IF lv_aubel IS INITIAL.
    PERFORM log_error USING lv_vbeln
                            'VBRK_ERR'
                            '无法获取销售订单号'.
    RETURN.
  ENDIF.

*----------------------------------------------------------------------*
* 4. 从VBKD获取PI号（BSTKD）
*----------------------------------------------------------------------*
  SELECT SINGLE bstkd
    FROM vbkd
    INTO @lv_bstkd
   WHERE vbeln = @lv_aubel
     AND posnr = '000000'.

  IF sy-subrc <> 0 OR lv_bstkd IS INITIAL.
    PERFORM log_error USING lv_vbeln
                            'VBKD_EMPTY'
                            'VBKD-BSTKD为空'.
    RETURN.
  ENDIF.

*----------------------------------------------------------------------*
* 5. 截断保护
*----------------------------------------------------------------------*
  IF strlen( lv_bstkd ) > 22.
    lv_pi = lv_bstkd(22).
    lv_orig_pi = lv_bstkd.
    PERFORM log_truncation USING lv_vbeln
                                  lv_orig_pi
                                  lv_pi.
  ELSE.
    lv_pi = lv_bstkd.
  ENDIF.

*----------------------------------------------------------------------*
* 6. 写入PI号到BSEGSUB
*----------------------------------------------------------------------*
  PERFORM write_pi_to_bsegsub TABLES t_bsegsub
                               USING lv_pi.

ENDFUNCTION.

*&---------------------------------------------------------------------*
*& Form GET_PI_FROM_ORIGINAL
*&----------------------------------------------------------------------*
FORM get_pi_from_original USING pv_stblg TYPE belnr_d
                                pv_gjahr TYPE gjahr
                       CHANGING cv_pi TYPE zpiord.

  SELECT SINGLE zpiord
    FROM bseg
    INTO @cv_pi
   WHERE belnr = @pv_stblg
     AND gjahr = @pv_gjahr
     AND zpiord IS NOT INITIAL.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form GET_SALES_ORDER_FROM_DELIVERY
*&----------------------------------------------------------------------*
FORM get_sales_order_from_delivery USING pv_vgbel TYPE vbeln_vl
                                CHANGING cv_aubel TYPE vbeln_va.

  SELECT SINGLE vbelv
    FROM vbfa
    INTO @cv_aubel
   WHERE vbeln = @pv_vgbel
     AND vbtyp_v = 'C'  " 交货单凭证类型
     AND posnn = '000000'.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form WRITE_PI_TO_BSEGSUB
*&----------------------------------------------------------------------*
FORM write_pi_to_bsegsub TABLES pt_bsegsub STRUCTURE bseg_subst
                         USING uv_pi TYPE zpiord.

  FIELD-SYMBOLS: <fs_bsegsub> TYPE bseg_subst.

  LOOP AT pt_bsegsub ASSIGNING <fs_bsegsub>.

    " 客户行（KOART = 'D'）- 总是写入
    IF <fs_bsegsub>-koart = 'D'.
      <fs_bsegsub>-zpiord = uv_pi.

    " 收入行（KOART = 'S'）- 判断科目是否4开头
    ELSEIF <fs_bsegsub>-koart = 'S'.
      IF <fs_bsegsub>-hkont(1) = '4'.
        <fs_bsegsub>-zpiord = uv_pi.
      ENDIF.
    ENDIF.

  ENDLOOP.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form LOG_ERROR
*&----------------------------------------------------------------------*
FORM log_error USING uv_vbeln TYPE vbeln_vf
                     uv_log_type TYPE char10
                     uv_msg TYPE char200.

  DATA: ls_log TYPE zfi016_log.

  ls_log-mandt = sy-mandt.
  ls_log-vbeln = uv_vbeln.
  ls_log-log_type = uv_log_type.
  ls_log-msgty = 'E'.
  ls_log-msgtxt = uv_msg.
  ls_log-erdat = sy-datum.
  ls_log-erzet = sy-uzeit.

  PERFORM get_next_log_id CHANGING ls_log-log_id.

  TRY.
      INSERT zfi016_log FROM ls_log.
    CATCH cx_root.
      " 忽略日志写入错误，不影响业务
  ENDTRY.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form LOG_TRUNCATION
*&----------------------------------------------------------------------*
FORM log_truncation USING uv_vbeln TYPE vbeln_vf
                          uv_orig_pi TYPE char35
                          uv_trunc_pi TYPE char22.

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

  TRY.
      INSERT zfi016_log FROM ls_log.
    CATCH cx_root.
      " 忽略日志写入错误
  ENDTRY.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form GET_NEXT_LOG_ID
*&----------------------------------------------------------------------*
FORM get_next_log_id CHANGING cv_log_id TYPE num10.

  SELECT MAX( log_id )
    FROM zfi016_log
    INTO @cv_log_id.

  IF sy-subrc = 0 AND cv_log_id IS NOT INITIAL.
    cv_log_id = cv_log_id + 1.
  ELSE.
    cv_log_id = 1.
  ENDIF.

ENDFORM.
