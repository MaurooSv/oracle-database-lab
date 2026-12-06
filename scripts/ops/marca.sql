-- scripts/ops/marca.sql — genera una marca temporal UTC para las evidencias SPOOL.
-- Uso desde SQLcl: @scripts/ops/marca
SET VERIFY OFF
COLUMN marca NEW_VALUE marca NOPRINT
SELECT TO_CHAR(SYS_EXTRACT_UTC(SYSTIMESTAMP),
               'YYYYMMDD"T"HH24MISS"Z"') AS marca
  FROM dual;
CLEAR COLUMNS
