-- 표준 역명 규칙 : 정책 효과를 검증하기 위해서는 정책 이전의 역명을 이용하기보다 정책 이후 사용되는 역명을 이용한다
    -- 이를 위해서 가장 마지막 사용월의 역명을 이용한다
-- 호선명, 역명 조합의 전체 714건을 이용한다
CREATE TABLE ref_station_name_map (
    LINE_NAME VARCHAR2(30 CHAR),
    STATION_NAME VARCHAR2(50 CHAR),
    STD_LINE_NAME VARCHAR2(40 CHAR) NOT NULL,
    STD_STATION_NAME VARCHAR2(60 CHAR) NOT NULL,
    MODIFY_TYPE VARCHAR2(50 CHAR) NOT NULL CONSTRAINT REF_STATION_NAME_MAP_TYPE_CK CHECK (MODIFY_TYPE IN ('표기 변경', '부역명 추가', '부역명 변경', '부역명 삭제', '역명 변경', '호선명 변경', '변경 없음')),
    REASON VARCHAR2(500 CHAR),
    CONSTRAINT REF_STATION_NAME_MAP_PK PRIMARY KEY(LINE_NAME, STATION_NAME)
);

-- 재실행시 TRUNCATE TABLE 먼저 실행 후 재실행한다
INSERT INTO ref_station_name_map (LINE_NAME, STATION_NAME, STD_LINE_NAME, STD_STATION_NAME, MODIFY_TYPE, REASON)
SELECT LINE_NAME, STATION_NAME, LINE_NAME, STATION_NAME, '변경 없음', NULL
FROM CLN_SUBWAY_HOURLY_RIDERSHIP
GROUP BY LINE_NAME, STATION_NAME;


CREATE OR REPLACE VIEW V_STATION_NAME_LIKE_CANDIDATE AS
    WITH COMBINATION_MONTH AS (
        SELECT LINE_NAME, STATION_NAME, MAX(USED_MONTH) AS 마지막_사용월, MIN(USED_MONTH) AS 처음_사용월, COUNT(USED_MONTH) AS 나온_달_수
        FROM CLN_SUBWAY_HOURLY_RIDERSHIP
        GROUP BY LINE_NAME, STATION_NAME
    ),
    ALL_CANDIDATE AS (
        SELECT L.LINE_NAME, L.STATION_NAME AS 사라진_역, L.마지막_사용월, L.처음_사용월 , S.STATION_NAME AS 변경된_역명, S.처음_사용월 AS 변경된_역_처음_사용월
        FROM (
            SELECT LINE_NAME, STATION_NAME, 마지막_사용월, 처음_사용월
            FROM COMBINATION_MONTH
        ) L
        JOIN (
            SELECT LINE_NAME, STATION_NAME, 마지막_사용월, 처음_사용월
            FROM COMBINATION_MONTH
        ) S ON L.LINE_NAME = S.LINE_NAME AND S.처음_사용월 = TO_CHAR(ADD_MONTHS(TO_DATE(L.마지막_사용월,'YYYYMM'), 1), 'YYYYMM')
    ),
    LIKE_CANDIDATE AS (
        SELECT *
        FROM ALL_CANDIDATE
        WHERE 변경된_역명 LIKE 사라진_역 || '%' -- 역명에 부역명 (중괄호로 감싸진 역명)이 붙은 역 찾기
    )
    SELECT * FROM LIKE_CANDIDATE;



--  부역명이 추가된 역명 수정 업데이트
UPDATE ref_station_name_map M
SET (STD_STATION_NAME, MODIFY_TYPE, REASON) = (
        SELECT 변경된_역명, '부역명 추가', 'LIKE 자동 판정 : '|| V.마지막_사용월 || '까지 옛 이름, ' || V.변경된_역_처음_사용월 || '부터 변경된 이름'
        FROM V_STATION_NAME_LIKE_CANDIDATE V
        WHERE M.LINE_NAME = V.LINE_NAME AND M.STATION_NAME = V.사라진_역
    )
WHERE EXISTS (SELECT LINE_NAME, 사라진_역 FROM V_STATION_NAME_LIKE_CANDIDATE V WHERE M.LINE_NAME = V.LINE_NAME AND M.STATION_NAME = V.사라진_역);

-- SELECT COUNT(*) FROM REF_STATION_NAME_MAP M WHERE EXISTS (SELECT LINE_NAME, 사라진_역 FROM V_STATION_NAME_LIKE_CANDIDATE V WHERE M.LINE_NAME = V.LINE_NAME AND M.STATION_NAME = V.사라진_역)

-- MODIFY_TYPE이 변경없음이 아닌 행의 개수
SELECT COUNT(*)
FROM REF_STATION_NAME_MAP
WHERE MODIFY_TYPE <> '변경 없음';


SELECT *
FROM (
    SELECT LINE_NAME, STATION_NAME, MAX(USED_MONTH) AS MAX_USED_MONTH
    FROM CLN_SUBWAY_HOURLY_RIDERSHIP
    GROUP BY LINE_NAME, STATION_NAME
) C
JOIN
(
    SELECT *
    FROM REF_STATION_NAME_MAP
) R ON C.LINE_NAME = R.LINE_NAME AND C.STATION_NAME = R.STATION_NAME
WHERE C.MAX_USED_MONTH < (SELECT MAX(USED_MONTH) FROM CLN_SUBWAY_HOURLY_RIDERSHIP) AND R.MODIFY_TYPE = '변경 없음';



WITH COMBINATION_MONTH AS (
        SELECT LINE_NAME, STATION_NAME, MAX(USED_MONTH) AS 마지막_사용월, MIN(USED_MONTH) AS 처음_사용월, COUNT(USED_MONTH) AS 나온_달_수
        FROM CLN_SUBWAY_HOURLY_RIDERSHIP
        GROUP BY LINE_NAME, STATION_NAME
    ),
    ALL_CANDIDATE AS (
        SELECT L.LINE_NAME, L.STATION_NAME AS 사라진_역, L.마지막_사용월, L.처음_사용월 , S.STATION_NAME AS 변경된_역명, S.처음_사용월 AS 변경된_역_처음_사용월
        FROM (
            SELECT LINE_NAME, STATION_NAME, 마지막_사용월, 처음_사용월
            FROM COMBINATION_MONTH
        ) L
        JOIN (
            SELECT LINE_NAME, STATION_NAME, 마지막_사용월, 처음_사용월
            FROM COMBINATION_MONTH
        ) S ON L.LINE_NAME = S.LINE_NAME AND S.처음_사용월 = TO_CHAR(ADD_MONTHS(TO_DATE(L.마지막_사용월,'YYYYMM'), 1), 'YYYYMM')
    ),
    MANUAL_CANDIDATE AS (
    -- LIKE로 처리된 역을 뺀 후보 (이미 작성한 NOT EXISTS와 같음)
    SELECT *
    FROM ALL_CANDIDATE A
    WHERE NOT EXISTS (
        SELECT 1 FROM V_STATION_NAME_LIKE_CANDIDATE V
        WHERE V.LINE_NAME = A.LINE_NAME
        AND A.사라진_역 = V.사라진_역)
    ),
    MONTH_BOARD AS (
        -- 행마다 월 승차 합계(24개 BOARD 열의 합)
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
    SELECT A.LINE_NAME, A.사라진_역, A.마지막_사용월, O.월_승차_합계 AS 옛_역명_승차_합계,
           A.변경된_역명, A.변경된_역_처음_사용월, N.월_승차_합계 AS 새_이름_합계
    FROM MANUAL_CANDIDATE A
    JOIN MONTH_BOARD O ON O.LINE_NAME = A.LINE_NAME
                      AND O.STATION_NAME = A.사라진_역
                      AND O.USED_MONTH = A.마지막_사용월
    JOIN MONTH_BOARD N ON N.LINE_NAME = A.LINE_NAME
                      AND N.STATION_NAME = A.변경된_역명
                      AND N.USED_MONTH = A.변경된_역_처음_사용월
    ORDER BY A.마지막_사용월, A.LINE_NAME;

UPDATE REF_STATION_NAME_MAP M
SET STD_STATION_NAME = '한국항공대' , MODIFY_TYPE = '역명 변경' , REASON = '수동 판정 : 202312까지 옛 역명, 202401부터 변경된 역명 | 역명_변경_전월_승차인원_합계 : 66,504 -> 50,694'
WHERE M.STATION_NAME = '화전' AND M.LINE_NAME = '경의선';

UPDATE REF_STATION_NAME_MAP M
SET STD_STATION_NAME = '청량리(서울시립대입구)' , MODIFY_TYPE = '부역명 변경' , REASON = '수동 판정 : 201609까지 옛 역명, 201610부터 변경된 역명 | 역명_변경_전월_승차인원_합계 : 881,993 -> 912,324'
WHERE M.STATION_NAME = '청량리(지하)' AND M.LINE_NAME = '1호선';

UPDATE REF_STATION_NAME_MAP M
SET STD_STATION_NAME = '동두천중앙' , MODIFY_TYPE = '표기 변경' , REASON = '수동 판정 : 201609까지 옛 역명, 201610부터 변경된 역명 | 역명_변경_전월_승차인원_합계 : 122,248 -> 130,507'
WHERE M.STATION_NAME = '동두천 중앙' AND M.LINE_NAME = '경원선';

UPDATE REF_STATION_NAME_MAP M
SET STD_STATION_NAME = '평택지제' , MODIFY_TYPE = '역명 변경' , REASON = '수동 판정 : 202104까지 옛 역명, 202105부터 변경된 역명 | 역명_변경_전월_승차인원_합계 : 82,389 -> 83,554'
WHERE M.STATION_NAME = '지제' AND M.LINE_NAME = '경부선';

UPDATE REF_STATION_NAME_MAP M
SET STD_STATION_NAME = '인천공항1터미널' , MODIFY_TYPE = '역명 변경' , REASON = '수동 판정 : 201711까지 옛 역명, 201712부터 변경된 역명 | 역명_변경_전월_승차인원_합계 : 511,171 -> 568,634'
WHERE M.STATION_NAME = '인천국제공항' AND M.LINE_NAME = '공항철도 1호선';

UPDATE REF_STATION_NAME_MAP M
SET STD_STATION_NAME = '불암산' , MODIFY_TYPE = '역명 변경' , REASON = '수동 판정 : 202503까지 옛 역명, 202504부터 변경된 역명 | 역명_변경_전월_승차인원_합계 : 293,249 -> 295,175'
WHERE M.STATION_NAME = '당고개' AND M.LINE_NAME = '4호선';

UPDATE REF_STATION_NAME_MAP M
SET STD_STATION_NAME = '잠실새내' , MODIFY_TYPE = '역명 변경' , REASON = '수동 판정 : 201611까지 옛 역명, 201612부터 변경된 역명 | 역명_변경_전월_승차인원_합계 : 824,817 -> 865,040'
WHERE M.STATION_NAME = '신천' AND M.LINE_NAME = '2호선';

UPDATE REF_STATION_NAME_MAP M
SET STD_STATION_NAME = '청산' , MODIFY_TYPE = '역명 변경' , REASON = '수동 판정 : 202312까지 옛 역명, 202401부터 변경된 역명 | 역명_변경_전월_승차인원_합계 : 2,247 -> 3,647'
WHERE M.STATION_NAME = '초성리' AND M.LINE_NAME = '경원선';

UPDATE REF_STATION_NAME_MAP M
SET STD_STATION_NAME = '쌍용(나사렛대)' , MODIFY_TYPE = '역명 변경' , REASON = '수동 판정 : 201609까지 옛 역명, 201610부터 변경된 역명 | 역명_변경_전월_승차인원_합계 : 89,499 -> 95,114'
WHERE M.STATION_NAME = '쌍용동' AND M.LINE_NAME = '장항선';

UPDATE REF_STATION_NAME_MAP M
SET STD_STATION_NAME = '청량리(서울시립대입구)' , MODIFY_TYPE = '부역명 변경' , REASON = '수동 판정 : 201609까지 옛 역명, 201610부터 변경된 역명 | 역명_변경_전월_승차인원_합계 : 462,587 -> 468,418'
WHERE M.STATION_NAME = '청량리(지상)' AND M.LINE_NAME = '경원선';

UPDATE REF_STATION_NAME_MAP M
SET STD_STATION_NAME = '자양(뚝섬한강공원)' , MODIFY_TYPE = '역명 변경' , REASON = '수동 판정 : 202402까지 옛 역명, 202403부터 변경된 역명 | 역명_변경_전월_승차인원_합계 : 223,953 -> 297,422'
WHERE M.STATION_NAME = '뚝섬유원지' AND M.LINE_NAME = '7호선';

UPDATE REF_STATION_NAME_MAP M
SET STD_STATION_NAME = '숙대입구(서울시교육청)' , MODIFY_TYPE = '부역명 변경' , REASON = '수동 판정 : 202607까지 옛 역명, 202608부터 변경된 역명 | 역명_변경_전월_승차인원_합계 : 448,822 -> 426,089'
WHERE M.STATION_NAME = '숙대입구(갈월)' AND M.LINE_NAME = '4호선';

UPDATE REF_STATION_NAME_MAP M
SET STD_STATION_NAME = '숙대입구(서울시교육청)', MODIFY_TYPE = '부역명 추가', REASON = '연쇄 변경 : 숙대입구 (~201609) -> 숙대입구(갈월) (~202607) -> 숙대입구(서울시교육청) (202608~)'
WHERE M.STATION_NAME = '숙대입구' AND M.LINE_NAME = '4호선';

-- (셀프조인 다단계 이력 조회) 수정 사항이 '변경 없음'이 아니며, 변경된 호선명과 변경되기 전 호선명이 서로 같은 조건으로 조인을 진행하며,
-- 그 중 변경된 역명과 변경되기 전의 역명이 서로 같은 것을 결과로 도출한다
SELECT MR.LINE_NAME ,MR.STATION_NAME, MR.STD_STATION_NAME , SR.STD_STATION_NAME AS 최종_표준_역명
FROM REF_STATION_NAME_MAP MR
JOIN REF_STATION_NAME_MAP SR ON MR.STD_LINE_NAME = SR.LINE_NAME
WHERE MR.STD_STATION_NAME = SR.STATION_NAME AND SR.MODIFY_TYPE <> '변경 없음';

COMMIT;