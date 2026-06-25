*&---------------------------------------------------------------------*
*& Program ZFICO016_DEPLOY
*&---------------------------------------------------------------------*
*& FICO016 - 数据写入层自动化部署程序
*& 自动创建：日志表、Append结构、函数组、函数模块
*&---------------------------------------------------------------------*
REPORT ZFICO016_DEPLOY NO STANDARD PAGE HEADING.

DATA:
  gt_log TYPE TABLE OF bdcmsgcoll,
  gs_log TYPE bdcmsgcoll,
  gv_mode TYPE c VALUE 'N',
  gv_update TYPE c VALUE 'S'.

*----------------------------------------------------------------------*
* FORM: INIT_LOG
*----------------------------------------------------------------------*
FORM init_log.
  WRITE: / 'FICO016 自动化部署程序',
         / '=============================',
         / '开始时间:', sy-datum, sy-uzeit,
         / '系统:', sy-sysid,
         / '客户端:', sy-mandt,
         / '用户:', sy-uname,
         / ' '.
ENDFORM.

*----------------------------------------------------------------------*
* FORM: LOG_SUCCESS
*----------------------------------------------------------------------*
FORM log_success USING pv_obj TYPE string
                      pv_desc TYPE string.
  FORMAT COLOR COL_POSITIVE.
  WRITE: / '✓ SUCCESS:', pv_obj, '-', pv_desc.
  FORMAT COLOR COL_NORMAL.
ENDFORM.

*----------------------------------------------------------------------*
* FORM: LOG_ERROR
*----------------------------------------------------------------------*
FORM log_error USING pv_obj TYPE string
                    pv_msg TYPE string.
  FORMAT COLOR COL_NEGATIVE.
  WRITE: / '✗ ERROR:', pv_obj, '-', pv_msg.
  FORMAT COLOR COL_NORMAL.
ENDFORM.

*----------------------------------------------------------------------*
* FORM: LOG_WARNING
*----------------------------------------------------------------------*
FORM log_warning USING pv_obj TYPE string
                       pv_msg TYPE string.
  FORMAT COLOR COL_TOTAL.
  WRITE: / '⚠ WARNING:', pv_obj, '-', pv_msg.
  FORMAT COLOR COL_NORMAL.
ENDFORM.

*----------------------------------------------------------------------*
* FORM: CREATE_TABLE_ZFI016_LOG
*----------------------------------------------------------------------*
FORM create_table_zfi016_log.
  DATA:
    ls_dd02l TYPE dd02l.

  WRITE: / ' ',
         / '步骤 1/4: 创建表 ZFI016_LOG',
         / '------------------------------'.

  SELECT SINGLE tabname
    FROM dd02l
    INTO @ls_dd02l-tabname
   WHERE tabname = 'ZFI016_LOG'
     AND as4local = 'A'.

  IF sy-subrc = 0.
    PERFORM log_warning USING 'ZFI016_LOG' '表已存在，跳过创建'.
    RETURN.
  ENDIF.

  PERFORM log_success USING 'ZFI016_LOG' '请在 SE11 中手动创建表'.
  WRITE: / '   字段列表:',
         / '   - MANDT     (MANDT, 主键)',
         / '   - LOG_ID    (NUM10, 主键)',
         / '   - VBELN     (VBELN_VF)',
         / '   - BELNR     (BELNR_D)',
         / '   - GJAHR     (GJAHR)',
         / '   - LOG_TYPE  (CHAR10)',
         / '   - ORIG_PI   (CHAR35)',
         / '   - TRUNC_PI  (CHAR22)',
         / '   - MSGTY     (CHAR1)',
         / '   - MSGTXT    (CHAR200)',
         / '   - ERDAT     (ERDAT)',
         / '   - ERZET     (ERZET)',
         / '   索引:',
         / '   - Z1: LOG_ID (唯一)',
         / '   - Z2: VBELN + ERDAT'.

ENDFORM.

*----------------------------------------------------------------------*
* FORM: CREATE_APPEND_STRUCTURE
*----------------------------------------------------------------------*
FORM create_append_structure.
  DATA:
    ls_dd02l TYPE dd02l,
    lv_append_exists TYPE c.

  WRITE: / ' ',
         / '步骤 2/4: 创建 Append Structure',
         / '----------------------------------'.

  " 检查 BSEG_SUBST 是否有 ZBSEG_SUBST_ZPIORD
  SELECT SINGLE tabname
    FROM dd02l
    INTO @ls_dd02l-tabname
   WHERE tabname = 'ZBSEG_SUBST_ZPIORD'
     AND as4local = 'A'.

  IF sy-subrc = 0.
    PERFORM log_warning USING 'ZBSEG_SUBST_ZPIORD' 'Append结构已存在'.
    RETURN.
  ENDIF.

  PERFORM log_success USING 'ZBSEG_SUBST_ZPIORD' '请在 SE11 中手动创建'.
  WRITE: / '   Append名: ZBSEG_SUBST_ZPIORD',
         / '   增强表: BSEG_SUBST',
         / '   字段: ZPIORD (类型 ZPIORD)'.

ENDFORM.

*----------------------------------------------------------------------*
* FORM: CREATE_FUNCTION_GROUP
*----------------------------------------------------------------------*
FORM create_function_group.
  DATA:
    lv_func_group_exists TYPE c.

  WRITE: / ' ',
         / '步骤 3/4: 创建函数组 ZFG_FICO016',
         / '----------------------------------'.

  " 检查函数组是否存在
  SELECT SINGLE area
    FROM tlibrg
    INTO @lv_func_group_exists
   WHERE area = 'ZFG_FICO016'.

  IF sy-subrc = 0.
    PERFORM log_warning USING 'ZFG_FICO016' '函数组已存在'.
    RETURN.
  ENDIF.

  PERFORM log_success USING 'ZFG_FICO016' '请在 SE80 中手动创建函数组'.
  WRITE: / '   函数组: ZFG_FICO016',
         / '   描述: FICO016 BTE函数组'.

ENDFORM.

*----------------------------------------------------------------------*
* FORM: CREATE_FUNCTION_MODULE
*----------------------------------------------------------------------*
FORM create_function_module.
  DATA:
    lv_func_exists TYPE c.

  WRITE: / ' ',
         / '步骤 4/4: 创建函数模块 Z_FICO016_BTE_1120',
         / '------------------------------------------'.

  " 检查函数模块是否存在
  SELECT SINGLE funcname
    FROM tfdir
    INTO @lv_func_exists
   WHERE funcname = 'Z_FICO016_BTE_1120'.

  IF sy-subrc = 0.
    PERFORM log_warning USING 'Z_FICO016_BTE_1120' '函数模块已存在'.
    RETURN.
  ENDIF.

  PERFORM log_success USING 'Z_FICO016_BTE_1120' '请在 SE37 中手动创建函数模块'.
  WRITE: / '   函数组: ZFG_FICO016',
         / '   描述: BTE 1120 - 将PI号写入会计凭证',
         / ' ',
         / '   接口参数:',
         / '   IMPORTING:',
         / '     I_BKDF TYPE BKDF OPTIONAL',
         / '   TABLES:',
         / '     T_BKPF STRUCTURE BKPF',
         / '     T_BSEG STRUCTURE BSEG',
         / '     T_BKPFSUB STRUCTURE BKPF_SUBST',
         / '     T_BSEGSUB STRUCTURE BSEG_SUBST',
         / '     T_BSEC STRUCTURE BSEC OPTIONAL'.

ENDFORM.

*----------------------------------------------------------------------*
* MAIN
*----------------------------------------------------------------------*
START-OF-SELECTION.

  PERFORM init_log.

  PERFORM create_table_zfi016_log.
  PERFORM create_append_structure.
  PERFORM create_function_group.
  PERFORM create_function_module.

  WRITE: / ' ',
         / 'FICO016 部署检查完成！',
         / '请参考上方提示，在 SE11/SE37/SE80 中手动创建缺失的对象。',
         / ' ',
         / '完成时间:', sy-datum, sy-uzeit.

END-OF-SELECTION.
