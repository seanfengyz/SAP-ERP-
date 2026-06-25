*&---------------------------------------------------------------------*
*& Search Help ZH_PIORD
*&---------------------------------------------------------------------*
*& Description: Search Help for PI Number
*&---------------------------------------------------------------------*

SEARCH HELP ZH_PIORD.
  DESCRIPTION 'PI号搜索帮助'.
  SELECTION METHOD ZTFI_PIORD.
  DIALOG TYPE DISPLAY VALUE LIST IMMEDIATELY.
  HOT KEY SPACE.

  PARAMETERS:
    PI_NO TYPE ZPIORD,
      LPOS 1,
      SPOS 1,
      SDEFAULT SPACE,
      SDISP ' '.

    KUNNR TYPE KUNNR,
      LPOS 2,
      SPOS 2,
      SDEFAULT SPACE,
      SDISP ' '.
ENDSEARCH.
