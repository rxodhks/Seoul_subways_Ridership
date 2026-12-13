--=====================================================================================================================
-- 정제 테이블 활용 (null 여부 검사)
DECLARE
    v_table_name VARCHAR2(100) := 'cln_subway_hourly_ridership';
    v_sql VARCHAR2(1000);
    v_has_null NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- [ ' || v_table_name || ' NULL 존재 여부 검사 ]--');
    FOR rec IN (
        SELECT COLUMN_NAME, NULLABLE
        FROM USER_TAB_COLUMNS
        WHERE TABLE_NAME = UPPER(v_table_name)
        ORDER BY COLUMN_ID
    ) LOOP
        IF rec.NULLABLE = 'N' THEN
            DBMS_OUTPUT.PUT_LINE(RPAD(rec.COLUMN_NAME, 30) || ' : N (NOT NULL 제약조건)');
        ELSE
            v_sql := 'SELECT COUNT(*) FROM ' || v_table_name || ' WHERE ' || rec.COLUMN_NAME || ' IS NULL AND ROWNUM = 1';

            EXECUTE IMMEDIATE v_sql INTO v_has_null;

            IF v_has_null > 0 THEN
                DBMS_OUTPUT.PUT_LINE(RPAD(rec.COLUMN_NAME, 30) || ' : Y (NULL 존재함)');
            ELSE
                DBMS_OUTPUT.PUT_LINE(RPAD(rec.COLUMN_NAME, 30) || ' : N (NULL 없음)');
            end if;
        end if;
    end loop;
end;