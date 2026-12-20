-- '표기 변경', '부역명 추가', '부역명 변경', '부역명 삭제', '역명 변경', '호선명 변경', '변경 없음'
-- MODIFY_TYPE이 변경없음이 아닌 행의 개수
SELECT COUNT(*) AS 수정_완료된_행
FROM REF_STATION_NAME_MAP
WHERE MODIFY_TYPE <> '변경 없음';

-- MODIFY_TYPE이 변경없음인 행의 개수
SELECT COUNT(*)
FROM REF_STATION_NAME_MAP
WHERE MODIFY_TYPE = '변경 없음';

-- 호선명이 변경된 역 찾기 (9호선2단계 -> 9호선2~3단계로 변화된 로우를 찾기 위함)
WITH COMBINATION_MONTH AS (
        SELECT LINE_NAME,STATION_NAME, MAX(USED_MONTH) AS 마지막_사용월, MIN(USED_MONTH) AS 처음_사용월, COUNT(DISTINCT USED_MONTH) AS 나온_달_수
        FROM CLN_SUBWAY_HOURLY_RIDERSHIP
        GROUP BY LINE_NAME, STATION_NAME
    ),
    ALL_CANDIDATE AS (
        SELECT L.LINE_NAME AS 변경전_호선명, L.STATION_NAME AS 변경전_역명, L.마지막_사용월, L.처음_사용월, S.LINE_NAME AS 변경된_호선명, S.STATION_NAME AS 변경된_역명, S.처음_사용월 AS 변경된_역_처음_사용월
        FROM (
            SELECT LINE_NAME, STATION_NAME, 마지막_사용월, 처음_사용월
            FROM COMBINATION_MONTH
        ) L
        JOIN (
            SELECT LINE_NAME, STATION_NAME, 마지막_사용월, 처음_사용월
            FROM COMBINATION_MONTH
        ) S ON L.LINE_NAME <> S.LINE_NAME AND L.STATION_NAME = S.STATION_NAME AND S.처음_사용월 = TO_CHAR(ADD_MONTHS(TO_DATE(L.마지막_사용월,'YYYYMM'), 1), 'YYYYMM')
    ),
    MONTH_BOARD AS (
        SELECT USED_MONTH, LINE_NAME, STATION_NAME,
                BOARD_0405 + BOARD_0506 + BOARD_0607 +
                BOARD_0708 + BOARD_0809 + BOARD_0910 +
                BOARD_1011 + BOARD_1112 + BOARD_1213 +
                BOARD_1314 + BOARD_1415 + BOARD_1516 +
                BOARD_1617 + BOARD_1718 + BOARD_1819 +
                BOARD_1920 + BOARD_2021 + BOARD_2122 +
                BOARD_2223 + BOARD_2324 + BOARD_0001 +
                BOARD_0102 + BOARD_0203 + BOARD_0304 AS 월_승차_합계
        FROM CLN_SUBWAY_HOURLY_RIDERSHIP
    )
    SELECT A.변경전_호선명, O.STATION_NAME AS 변경전_역명, A.마지막_사용월, O.월_승차_합계 AS 옛_호선_승차_합계,
           A.변경된_호선명, N.STATION_NAME AS 변경된_역명, A.변경된_역_처음_사용월, N.월_승차_합계 AS 새_호선_이름_합계
    FROM ALL_CANDIDATE A
    JOIN MONTH_BOARD O ON O.LINE_NAME = A.변경전_호선명
                        AND O.STATION_NAME = A.변경전_역명
                      AND O.USED_MONTH = A.마지막_사용월
    JOIN MONTH_BOARD N ON N.LINE_NAME = A.변경된_호선명
                        AND O.STATION_NAME = N.STATION_NAME
                      AND N.USED_MONTH = A.변경된_역_처음_사용월
    ORDER BY A.마지막_사용월, A.변경전_호선명;


-- 9호선2단계 (5행) : 호선명 변경
UPDATE REF_STATION_NAME_MAP M
SET STD_LINE_NAME = '9호선2~3단계', MODIFY_TYPE = '호선명 변경' , REASON = '수동 판정 : 201811까지 9호선2단계, 201812부터 9호선2~3단계 | 호선명_변경_전월_승차인원_합계 : 479,529 -> 549,406'
WHERE M.STATION_NAME = '봉은사' AND M.LINE_NAME = '9호선2단계';

UPDATE REF_STATION_NAME_MAP M
SET STD_LINE_NAME = '9호선2~3단계', MODIFY_TYPE = '호선명 변경' , REASON = '수동 판정 : 201811까지 9호선2단계, 201812부터 9호선2~3단계 | 호선명_변경_전월_승차인원_합계 : 163,375 -> 167,796'
WHERE M.STATION_NAME = '삼성중앙' AND M.LINE_NAME = '9호선2단계';

UPDATE REF_STATION_NAME_MAP M
SET STD_LINE_NAME = '9호선2~3단계', MODIFY_TYPE = '호선명 변경' , REASON = '수동 판정 : 201811까지 9호선2단계, 201812부터 9호선2~3단계 | 호선명_변경_전월_승차인원_합계 : 226,564 -> 234,850'
WHERE M.STATION_NAME = '선정릉' AND M.LINE_NAME = '9호선2단계';

UPDATE REF_STATION_NAME_MAP M
SET STD_LINE_NAME = '9호선2~3단계', MODIFY_TYPE = '호선명 변경' , REASON = '수동 판정 : 201811까지 9호선2단계, 201812부터 9호선2~3단계 | 호선명_변경_전월_승차인원_합계 : 262,851 -> 274,683'
WHERE M.STATION_NAME = '언주' AND M.LINE_NAME = '9호선2단계';

UPDATE REF_STATION_NAME_MAP M
SET STD_LINE_NAME = '9호선2~3단계', MODIFY_TYPE = '호선명 변경' , REASON = '수동 판정 : 201811까지 9호선2단계, 201812부터 9호선2~3단계 | 호선명_변경_전월_승차인원_합계 : 212,243 -> 146,049'
WHERE M.STATION_NAME = '종합운동장' AND M.LINE_NAME = '9호선2단계';

COMMIT


-- 상봉(시외버스터미널) 2행(7호선, 중앙선) 처리
WITH CM AS (
    SELECT LINE_NAME, STATION_NAME, MAX(USED_MONTH) AS 마지막_사용월
    FROM CLN_SUBWAY_HOURLY_RIDERSHIP
    GROUP BY LINE_NAME, STATION_NAME
    HAVING MAX(USED_MONTH) < (SELECT MAX(USED_MONTH) FROM CLN_SUBWAY_HOURLY_RIDERSHIP)
), MONTH_TOTAL_BOARDINGS AS (
    SELECT USED_MONTH, LINE_NAME, STATION_NAME,
                BOARD_0405 + BOARD_0506 + BOARD_0607 +
                BOARD_0708 + BOARD_0809 + BOARD_0910 +
                BOARD_1011 + BOARD_1112 + BOARD_1213 +
                BOARD_1314 + BOARD_1415 + BOARD_1516 +
                BOARD_1617 + BOARD_1718 + BOARD_1819 +
                BOARD_1920 + BOARD_2021 + BOARD_2122 +
                BOARD_2223 + BOARD_2324 + BOARD_0001 +
                BOARD_0102 + BOARD_0203 + BOARD_0304 AS 월_승차_합계
    FROM CLN_SUBWAY_HOURLY_RIDERSHIP
)
SELECT L.LINE_NAME, L.STATION_NAME AS 사라진_역, L.마지막_사용월, B1.월_승차_합계 AS 마지막_달_승차인원, C.STATION_NAME AS 다음달에_나타난_역, C.USED_MONTH AS 처음_사용된_월, C.월_승차_합계 AS 처음_사용된_달_승차인원
FROM CM L
JOIN MONTH_TOTAL_BOARDINGS C
    ON L.LINE_NAME = C.LINE_NAME
    AND C.USED_MONTH = TO_CHAR(ADD_MONTHS(TO_DATE(L.마지막_사용월,'YYYYMM'), 1), 'YYYYMM')
JOIN MONTH_TOTAL_BOARDINGS B1
    ON L.LINE_NAME = B1.LINE_NAME
    AND L.STATION_NAME = B1.STATION_NAME
    AND L.마지막_사용월 = B1.USED_MONTH
WHERE NOT EXISTS (
    SELECT 1
    FROM CLN_SUBWAY_HOURLY_RIDERSHIP P
    WHERE P.LINE_NAME = C.LINE_NAME
    AND P.STATION_NAME = C.STATION_NAME
    AND P.USED_MONTH = L.마지막_사용월
) AND L.STATION_NAME LIKE '상봉%';


UPDATE REF_STATION_NAME_MAP M
SET STD_STATION_NAME = '상봉', MODIFY_TYPE = '부역명 삭제' , REASON = '수동 판정 : 202312까지의 역명은 상봉(시외버스터미널), 202401부터 변경된 역명은 상봉 | 부역명_제거_전월_승차인원_합계 : 170,004 -> 167,421'
WHERE M.STATION_NAME = '상봉(시외버스터미널)' AND M.LINE_NAME = '중앙선';

UPDATE REF_STATION_NAME_MAP M
SET STD_STATION_NAME = '상봉', MODIFY_TYPE = '부역명 삭제' , REASON = '수동 판정 : 202312까지의 역명은 상봉(시외버스터미널), 202401부터 변경된 역명은 상봉 | 부역명_제거_전월_승차인원_합계 : 514,131 -> 505,214'
WHERE M.STATION_NAME = '상봉(시외버스터미널)' AND M.LINE_NAME = '7호선';

COMMIT;



