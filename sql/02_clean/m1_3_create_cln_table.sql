--=====================================================================================================
-- 정제 테이블 생성 및 검증
-- 중복 제거를 진행하는 과정에서 load_file_* , loaded_at은 중복 판단 기준에서 제외한다.
-- 매달 새 데이터를 적재하게 되는 과정에서 새로운 데이터와 기존에 있던 데이터의 원본 경로 그리고 적재 날짜는 다르기 때문

-- CREATE TABLE cln_subway_hourly_ridership AS
--     SELECT
--         TRIM(used_month) AS used_month,
--         SUBSTR(TRIM(used_month), 1,4) AS base_year,
--         SUBSTR(TRIM(used_month), 5,2) AS base_month,
--         TRIM(line_name) AS line_name,
--         TRIM(REGEXP_REPLACE(station_name, '\(.*\)', '')) AS station_name,
--         TRIM(REGEXP_SUBSTR(station_name, '\(([^)]+)\)', 1,1,NULL,1)) AS sub_station_name,
--         NVL(BOARD_0405, 0) AS board_0405,
--         NVL(ALIGHT_0405, 0) AS alight_0405
--     FROM RAW_SUBWAY_HOURLY_RIDERSHIP;

-- 실행 가능한 SQL 쿼리 자동 조립 (메타 쿼리)
-- COLUMN_NAME을 , 로 이어 붙이고 기존 테이블 COLUMN_ID 순으로 정렬하여 기존 테이블과의 컬럼 순서를 지킨다.
-- (아래 쿼리 우선 실행)
SELECT 'CREATE TABLE CLN_SUBWAY_HOURLY_RIDERSHIP AS SELECT DISTINCT ' ||
       LISTAGG(COLUMN_NAME, ', ') WITHIN GROUP (ORDER BY COLUMN_ID) ||
       ' FROM RAW_SUBWAY_HOURLY_RIDERSHIP;' AS GENERATED_DDL
FROM USER_TAB_COLUMNS
WHERE TABLE_NAME = 'RAW_SUBWAY_HOURLY_RIDERSHIP'
    -- LOAD_FILE_*, LOADED_AT에 대해서는 여러 번 적재된 같은 행을 하나로 합치면, 그 행이 어느 파일에서 왔는지 하나로 정할 수 없기 때문에 정제 테이블에 적재하지 않는다
  AND COLUMN_NAME NOT IN ('LOAD_FILE_PATH', 'LOAD_FILE_NAME', 'LOADED_AT');

-- 정제 테이블이 존재할 시 DROP
DROP TABLE IF EXISTS CLN_SUBWAY_HOURLY_RIDERSHIP;

-- 위 메타 쿼리 결과 값
-- (매달 테이블 갱신을 위해서 DROP 이후 다시 생성)
CREATE TABLE CLN_SUBWAY_HOURLY_RIDERSHIP AS
    SELECT DISTINCT USED_MONTH,
                    LINE_NAME,
                    STATION_NAME,
                    BOARD_0405,
                    ALIGHT_0405,
                    BOARD_0506,
                    ALIGHT_0506,
                    BOARD_0607,
                    ALIGHT_0607,
                    BOARD_0708,
                    ALIGHT_0708,
                    BOARD_0809,
                    ALIGHT_0809,
                    BOARD_0910,
                    ALIGHT_0910,
                    BOARD_1011,
                    ALIGHT_1011,
                    BOARD_1112,
                    ALIGHT_1112,
                    BOARD_1213,
                    ALIGHT_1213,
                    BOARD_1314,
                    ALIGHT_1314,
                    BOARD_1415,
                    ALIGHT_1415,
                    BOARD_1516,
                    ALIGHT_1516,
                    BOARD_1617,
                    ALIGHT_1617,
                    BOARD_1718,
                    ALIGHT_1718,
                    BOARD_1819,
                    ALIGHT_1819,
                    BOARD_1920,
                    ALIGHT_1920,
                    BOARD_2021,
                    ALIGHT_2021,
                    BOARD_2122,
                    ALIGHT_2122,
                    BOARD_2223,
                    ALIGHT_2223,
                    BOARD_2324,
                    ALIGHT_2324,
                    BOARD_0001,
                    ALIGHT_0001,
                    BOARD_0102,
                    ALIGHT_0102,
                    BOARD_0203,
                    ALIGHT_0203,
                    BOARD_0304,
                    ALIGHT_0304,
                    SRC_WORK_DATE
FROM RAW_SUBWAY_HOURLY_RIDERSHIP;