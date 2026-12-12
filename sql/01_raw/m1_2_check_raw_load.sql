-- 전체 행 수: 86,702
-- 사용월: 서로 다른 값 143개, 최소 201501, 최대 202611
-- 2026년 3월(202603) 1,240행, 7월(202607) 1,242행
-- NULL 0건: 사용월·호선명·지하철역과 수치열 48개 모두
-- 07~08시 승차(BOARD_0708) 합계: 2,343,182,391
-- 파일 정보 UPDATE 뒤 load_file_path, load_file_name NULL 0건

SELECT COUNT(*) AS 전체_행_수 FROM RAW_SUBWAY_HOURLY_RIDERSHIP;

SELECT COUNT(DISTINCT USED_MONTH) AS 서로_다른_사용월_수, MIN(USED_MONTH) AS 가장_오래전_사용월,
       MAX(USED_MONTH) AS 가장_최근_사용월
FROM RAW_SUBWAY_HOURLY_RIDERSHIP;

SELECT
    COUNT(
    CASE WHEN
        USED_MONTH = '202603' THEN 1
    END
    ) AS "2026 03 로우 수 전체합계",
    COUNT(
        CASE WHEN
            USED_MONTH = '202607' THEN 1
    END
    ) AS "2026 07 로우 수 전체합계"
FROM RAW_SUBWAY_HOURLY_RIDERSHIP;


SELECT SUM(BOARD_0708)
FROM RAW_SUBWAY_HOURLY_RIDERSHIP;

SELECT COUNT(*) AS 파일_경로_및_파일명_NULL인_로우_수
FROM RAW_SUBWAY_HOURLY_RIDERSHIP
WHERE LOAD_FILE_PATH IS NULL OR LOAD_FILE_NAME IS NULL;


-- ==================================================================================================================