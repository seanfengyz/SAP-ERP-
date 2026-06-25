*&---------------------------------------------------------------------*
*& Table ZFI016_LOG
*&---------------------------------------------------------------------*
*& Description: BTE 1120 Processing Log Table
*&---------------------------------------------------------------------*

TABLE ZFI016_LOG.
  DESCRIPTION 'BTE处理日志表'.
  DELIVERY CLASS A.
  DATA MAINTENANCE ALLOWED.

  FIELDS:
    MANDT TYPE MANDT,
    LOG_ID TYPE NUM10,
    VBELN TYPE VBELN_VF,
    BELNR TYPE BELNR_D,
    GJAHR TYPE GJAHR,
    LOG_TYPE TYPE CHAR10,
    ORIG_PI TYPE CHAR35,
    TRUNC_PI TYPE CHAR22,
    MSGTY TYPE CHAR1,
    MSGTXT TYPE CHAR200,
    ERDAT TYPE ERDAT,
    ERZET TYPE ERZET.

  KEY FIELDS:
    MANDT,
    LOG_ID.

  TECHNICAL SETTINGS:
    DATA CLASS APPL0,
    SIZE CATEGORY 0,
    BUFFERING ALLOWED,
    BUFFERING TYPE FULL,
    LOG DATA CHANGES NO.

  INDEXES:
    INDEX Z1:
      UNIQUE YES,
      FIELDS LOG_ID,
      DESCRIPTION '主键索引'.

    INDEX Z2:
      UNIQUE NO,
      FIELDS VBELN, ERDAT,
      DESCRIPTION '按发票号和日期索引'.
ENDTABLE.
