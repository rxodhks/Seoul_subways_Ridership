-- ==================================================================================================================
-- 정제 테이블 검증
-- • 정제 후 전체 85,461행
    SELECT COUNT(*) FROM CLN_SUBWAY_HOURLY_RIDERSHIP;

-- • 2026년 3월 620행, 7월 621행
    SELECT COUNT(
        CASE WHEN
            USED_MONTH = '202603' THEN 1
        END
    ) AS "2026 03 로우 수 전체합계 (정제)",
    COUNT( CASE WHEN USED_MONTH = '202607' THEN 1 END) AS "2026 07 로우 수 전체합계 (정제)"
    FROM CLN_SUBWAY_HOURLY_RIDERSHIP;

-- • 정제 테이블에서 원본 52열 기준 완전 중복 0건


-- • 키(사용월·호선명·지하철역) 중복은 경의선 84그룹만 남는다
    SELECT USED_MONTH, LINE_NAME, STATION_NAME, COUNT(*) AS 중복건수
    FROM CLN_SUBWAY_HOURLY_RIDERSHIP
    GROUP BY USED_MONTH, LINE_NAME, STATION_NAME
    HAVING COUNT(*) > 1
    ORDER BY 중복건수 DESC;

-- • 07~08시 승차 합은 RAW보다 줄어든다 (정제 후 RAW와 CLN 차이 34,960,852)
    WITH AGG_RAW AS (
        SELECT USED_MONTH, GROUPING(USED_MONTH) AS IS_TOTAL, COUNT(*) AS CNT_RAW , SUM(BOARD_0708) AS SUM_RAW
        FROM RAW_SUBWAY_HOURLY_RIDERSHIP
        GROUP BY ROLLUP(USED_MONTH)
    ),
    AGG_CLN AS (
        SELECT USED_MONTH, GROUPING(USED_MONTH) AS IS_TOTAL, COUNT(*) AS CNT_CLN, SUM(BOARD_0708) AS SUM_CLN
        FROM CLN_SUBWAY_HOURLY_RIDERSHIP
        GROUP BY ROLLUP(USED_MONTH)
    )
    SELECT CASE WHEN COALESCE(a.IS_TOTAL, b.IS_TOTAL) = 1 THEN '전체 총계'
        ELSE COALESCE(a.USED_MONTH, b.USED_MONTH) END AS 사용월,
        NVL(a.CNT_RAW, 0) - NVL(b.CNT_CLN, 0) AS 건수_차이,
        NVL(a.SUM_RAW, 0) AS RAW_합계,
        NVL(b.SUM_CLN, 0) AS CLN_합계,
        NVL(a.SUM_RAW, 0) - NVL(b.SUM_CLN, 0) AS 합계_차이
    FROM AGG_RAW a
    FULL OUTER JOIN AGG_CLN b ON a.IS_TOTAL = b.IS_TOTAL
    AND NVL(a.USED_MONTH, 'NULL') = NVL(b.USED_MONTH, 'NULL')
    WHERE NVL(a.SUM_RAW, 0 ) != NVL(b.SUM_CLN, 0) OR NVL(a.CNT_RAW, 0) != NVL(b.CNT_CLN, 0)
    ORDER BY COALESCE(a.IS_TOTAL, b.IS_TOTAL), 사용월;
