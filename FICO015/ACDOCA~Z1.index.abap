*&---------------------------------------------------------------------*
*& Index ACDOCA~Z1
*&---------------------------------------------------------------------*
*& Description: Index for ZZPIORD field in ACDOCA table
*&---------------------------------------------------------------------*

INDEX ACDOCA~Z1.
  TABLE ACDOCA.
  UNIQUE NO.
  DESCRIPTION 'ZZPIORD索引'.

  FIELDS:
    ZZPIORD,
    RBUKRS,
    RLDNR,
    RYEAR.

ENDINDEX.
