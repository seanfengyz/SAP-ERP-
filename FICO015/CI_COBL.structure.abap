*&---------------------------------------------------------------------*
*& Structure Enhancement CI_COBL
*&---------------------------------------------------------------------*
*& Description: Add ZPIORD field to CI_COBL structure
*&---------------------------------------------------------------------*
*& Important: Directly add ZPIORD to CI_COBL, no Append Structure needed
*&---------------------------------------------------------------------*

STRUCTURE CI_COBL.
  INCLUDE CI_COBL.

  APPEND ZPIORD TYPE ZPIORD.
    COMMENT '客户PI号'.

ENDSTRUCTURE.
