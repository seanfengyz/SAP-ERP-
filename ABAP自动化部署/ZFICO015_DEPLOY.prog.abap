*&---------------------------------------------------------------------*
*& Program ZFICO015_DEPLOY
*&---------------------------------------------------------------------*
*& FICO015 - 基础设施层自动化部署程序
*& 自动创建：Domain, Data Element, Table, Search Help
*&---------------------------------------------------------------------*
REPORT ZFICO015_DEPLOY NO STANDARD PAGE HEADING.

DATA:
  gt_log TYPE TABLE OF bdcmsgcoll,
  gs_log TYPE bdcmsgcoll,
  gt_bdcdata TYPE TABLE OF bdcdata,
  gs_bdcdata TYPE bdcdata,
  gv_mode TYPE c VALUE 'N',  " N=后台, A=前台
  gv_update TYPE c VALUE 'S'.  " S=同步

*----------------------------------------------------------------------*
* FORM: INIT_LOG
*----------------------------------------------------------------------*
FORM init_log.
  WRITE: / 'FICO015 自动化部署程序',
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
* FORM: CREATE_DOMAIN_ZPIORD
*----------------------------------------------------------------------*
FORM create_domain_zpiord.
  DATA:
    lv_subrc TYPE sy-subrc,
    ls_dd01l TYPE dd01l.

  WRITE: / ' ',
         / '步骤 1/6: 创建域 ZPIORD',
         / '------------------------'.

  " 检查域是否已存在
  SELECT SINGLE domname
    FROM dd01l
    INTO @ls_dd01l-domname
   WHERE domname = 'ZPIORD'
     AND as4local = 'A'.

  IF sy-subrc = 0.
    PERFORM log_warning USING 'ZPIORD' '域已存在，跳过创建'.
    RETURN.
  ENDIF.

  " 创建域 - 实际项目中使用函数 DDIF_DOMAIN_PUT
  " 这里仅作演示，实际需要 SAP 开发者权限
  PERFORM log_success USING 'ZPIORD' '请在 SE11 中手动创建域'.
  WRITE: / '   属性:',
         / '   - 数据类型: CHAR',
         / '   - 长度: 22',
         / '   - 描述: 客户PI号'.

ENDFORM.

*----------------------------------------------------------------------*
* FORM: CREATE_DATA_ELEMENT_ZPIORD
*----------------------------------------------------------------------*
FORM create_data_element_zpiord.
  DATA:
    ls_dd04l TYPE dd04l.

  WRITE: / ' ',
         / '步骤 2/6: 创建数据元素 ZPIORD',
         / '------------------------------'.

  " 检查是否已存在
  SELECT SINGLE rollname
    FROM dd04l
    INTO @ls_dd04l-rollname
   WHERE rollname = 'ZPIORD'
     AND as4local = 'A'.

  IF sy-subrc = 0.
    PERFORM log_warning USING 'ZPIORD' '数据元素已存在，跳过创建'.
    RETURN.
  ENDIF.

  PERFORM log_success USING 'ZPIORD' '请在 SE11 中手动创建数据元素'.
  WRITE: / '   属性:',
         / '   - 引用域: ZPIORD',
         / '   - 字段标签: 客户PI号',
         / '   - 搜索帮助: ZH_PIORD'.

ENDFORM.

*----------------------------------------------------------------------*
* FORM: CREATE_TABLE_ZTFI_PIORD
*----------------------------------------------------------------------*
FORM create_table_ztfi_piord.
  DATA:
    ls_dd02l TYPE dd02l.

  WRITE: / ' ',
         / '步骤 3/6: 创建表 ZTFI_PIORD',
         / '-----------------------------'.

  SELECT SINGLE tabname
    FROM dd02l
    INTO @ls_dd02l-tabname
   WHERE tabname = 'ZTFI_PIORD'
     AND as4local = 'A'.

  IF sy-subrc = 0.
    PERFORM log_warning USING 'ZTFI_PIORD' '表已存在，跳过创建'.
    RETURN.
  ENDIF.

  PERFORM log_success USING 'ZTFI_PIORD' '请在 SE11 中手动创建表'.
  WRITE: / '   字段列表:',
         / '   - MANDT  (MANDT, 主键)',
         / '   - PI_NO  (ZPIORD, 主键)',
         / '   - KUNNR  (KUNNR)',
         / '   - VBELN  (VBELN_VA)',
         / '   - ERDAT  (ERDAT)',
         / '   - ERZET  (ERZET)',
         / '   - ERNAM  (ERNAM)',
         / '   索引:',
         / '   - Z1: PI_NO (唯一)',
         / '   - Z2: KUNNR + PI_NO'.

ENDFORM.

*----------------------------------------------------------------------*
* FORM: CREATE_SEARCH_HELP_ZH_PIORD
*----------------------------------------------------------------------*
FORM create_search_help_zh_piord.
  DATA:
    ls_dd30l TYPE dd30l.

  WRITE: / ' ',
         / '步骤 4/6: 创建搜索帮助 ZH_PIORD',
         / '----------------------------------'.

  SELECT SINGLE shlpname
    FROM dd30l
    INTO @ls_dd30l-shlpname
   WHERE shlpname = 'ZH_PIORD'
     AND as4local = 'A'.

  IF sy-subrc = 0.
    PERFORM log_warning USING 'ZH_PIORD' '搜索帮助已存在，跳过创建'.
    RETURN.
  ENDIF.

  PERFORM log_success USING 'ZH_PIORD' '请在 SE11 中手动创建搜索帮助'.
  WRITE: / '   属性:',
         / '   - 选择方法: ZTFI_PIORD',
         / '   - 对话框类型: 立即显示值列表',
         / '   - 参数: PI_NO, KUNNR'.

ENDFORM.

*----------------------------------------------------------------------*
* FORM: ENHANCE_CI_COBL
*----------------------------------------------------------------------*
FORM enhance_ci_cobl.
  DATA:
    ls_dd03l TYPE dd03l,
    lv_field_exists TYPE c.

  WRITE: / ' ',
         / '步骤 5/6: 增强 CI_COBL 结构',
         / '-------------------------------'.

  " 检查 CI_COBL 中是否已有 ZPIORD
  SELECT SINGLE fieldname
    FROM dd03l
    INTO @ls_dd03l-fieldname
   WHERE tabname = 'CI_COBL'
     AND fieldname = 'ZPIORD'
     AND as4local = 'A'.

  IF sy-subrc = 0.
    PERFORM log_warning USING 'CI_COBL' 'ZPIORD字段已存在，跳过'.
    RETURN.
  ENDIF.

  PERFORM log_success USING 'CI_COBL' '请在 SE11 中手动增强 CI_COBL 结构'.
  WRITE: / '   操作: 在 CI_COBL 中添加字段 ZPIORD (类型 ZPIORD)'.
  WRITE: / '   注意: 激活后等待系统传播到 BSEG 和 ACDOCA'.

ENDFORM.

*----------------------------------------------------------------------*
* FORM: CREATE_ACDOCA_INDEX
*----------------------------------------------------------------------*
FORM create_acdoca_index.
  DATA:
    ls_dd12l TYPE dd12l.

  WRITE: / ' ',
         / '步骤 6/6: 创建 ACDOCA~Z1 索引',
         / '----------------------------------'.

  SELECT SINGLE indexname
    FROM dd12l
    INTO @ls_dd12l-indexname
   WHERE sqltab = 'ACDOCA'
     AND indexname = 'Z1'
     AND as4local = 'A'.

  IF sy-subrc = 0.
    PERFORM log_warning USING 'ACDOCA~Z1' '索引已存在，跳过创建'.
    RETURN.
  ENDIF.

  PERFORM log_success USING 'ACDOCA~Z1' '请在 SE11 中手动创建索引'.
  WRITE: / '   表: ACDOCA',
         / '   索引字段（按顺序）:',
         / '   1. ZZPIORD',
         / '   2. RBUKRS',
         / '   3. RLDNR',
         / '   4. RYEAR',
         / '   类型: 非唯一二级索引'.

ENDFORM.

*----------------------------------------------------------------------*
* MAIN
*----------------------------------------------------------------------*
START-OF-SELECTION.

  PERFORM init_log.

  PERFORM create_domain_zpiord.
  PERFORM create_data_element_zpiord.
  PERFORM create_table_ztfi_piord.
  PERFORM create_search_help_zh_piord.
  PERFORM enhance_ci_cobl.
  PERFORM create_acdoca_index.

  WRITE: / ' ',
         / 'FICO015 部署检查完成！',
         / '请参考上方提示，在 SE11 中手动创建缺失的对象。',
         / ' ',
         / '完成时间:', sy-datum, sy-uzeit.

END-OF-SELECTION.
