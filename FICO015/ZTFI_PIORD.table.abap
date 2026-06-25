*&---------------------------------------------------------------------*
*& Table ZTFI_PIORD
*&---------------------------------------------------------------------*
*& Description: PI Number Master Data Table
*&---------------------------------------------------------------------*

TABLE ZTFI_PIORD.
  DESCRIPTION 'PI号主数据表'.
  DELIVERY CLASS A.
  DATA MAINTENANCE ALLOWED.

  FIELDS:
    MANDT TYPE MANDT,
    PI_NO TYPE ZPIORD,
    KUNNR TYPE KUNNR,
    VBELN TYPE VBELN_VA,
    ERDAT TYPE ERDAT,
    ERZET TYPE ERZET,
    ERNAM TYPE ERNAM.

  KEY FIELDS:
    MANDT,
    PI_NO.

  TECHNICAL SETTINGS:
    DATA CLASS APPL0,
    SIZE CATEGORY 0,
    BUFFERING ALLOWED,
    BUFFERING TYPE FULL,
    LOG DATA CHANGES NO.

  INDEXES:
    INDEX Z1:
      UNIQUE YES,
      FIELDS PI_NO,
      DESCRIPTION '主键索引'.

    INDEX Z2:
      UNIQUE NO,
      FIELDS KUNNR, PI_NO,
      DESCRIPTION '按客户和PI号索引'.
ENDTABLE.
