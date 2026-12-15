-- ======================================================================================================
    -- 역명 매핑 --
-- (호선명, 지하철역)마다 처음 나온 사용월, 마지막 사용월, 나온 달 수를 구한다
    SELECT LINE_NAME, STATION_NAME, MAX(USED_MONTH) AS 마지막_사용월, MIN(USED_MONTH) AS 처음_사용월, COUNT(USED_MONTH) AS 나온_달_수
    FROM CLN_SUBWAY_HOURLY_RIDERSHIP
    GROUP BY LINE_NAME, STATION_NAME
    ORDER BY 마지막_사용월 DESC;

-- 마지막 달 전에 사라진 조합, 첫 달 이후에 새로 생긴 조합을 계산 (각각 93건, 166건)

    WITH COMBINATION_MONTH AS (
        SELECT LINE_NAME, STATION_NAME, MAX(USED_MONTH) AS 마지막_사용월, MIN(USED_MONTH) AS 처음_사용월, COUNT(USED_MONTH) AS 나온_달_수
        FROM CLN_SUBWAY_HOURLY_RIDERSHIP
        GROUP BY LINE_NAME, STATION_NAME
    )
    SELECT 마지막_달_전에_사라진_조합 , 첫_달_이후에_새로_생긴_조합
    FROM (
        SELECT COUNT(*) AS 마지막_달_전에_사라진_조합
        FROM COMBINATION_MONTH
        WHERE 마지막_사용월 != (SELECT MAX(USED_MONTH) FROM CLN_SUBWAY_HOURLY_RIDERSHIP)
    )
    CROSS JOIN(
        SELECT COUNT(*) AS 첫_달_이후에_새로_생긴_조합
        FROM COMBINATION_MONTH
        WHERE 처음_사용월 != (SELECT MIN(USED_MONTH) FROM CLN_SUBWAY_HOURLY_RIDERSHIP)
    );
    -- 위 JOIN 쿼리를 CASE WHEN 절을 이용한 쿼리로 변환 (나오는 결과값은 같음)
    WITH COMBINATION_MONTH AS (
        SELECT LINE_NAME, STATION_NAME, MAX(USED_MONTH) AS 마지막_사용월, MIN(USED_MONTH) AS 처음_사용월, COUNT(USED_MONTH) AS 나온_달_수
        FROM CLN_SUBWAY_HOURLY_RIDERSHIP
        GROUP BY LINE_NAME, STATION_NAME
    )
    SELECT COUNT(CASE WHEN 마지막_사용월 != (SELECT MAX(USED_MONTH) FROM CLN_SUBWAY_HOURLY_RIDERSHIP) THEN 1 END) AS 마지막_달_전에_사라진_조합,
           COUNT(CASE WHEN 처음_사용월 != (SELECT MIN(USED_MONTH) FROM CLN_SUBWAY_HOURLY_RIDERSHIP) THEN 1 END) AS 첫_달_이후에_새로_생긴_조합
    FROM COMBINATION_MONTH;


    -- 변화된 조합에 대한 목록 쿼리 생성 (기존 역명에서 괄호안 부가적인 역명이 추가록 붙은 역명들의 목록 생성)
    WITH COMBINATION_MONTH AS (
        SELECT LINE_NAME, STATION_NAME, MAX(USED_MONTH) AS 마지막_사용월, MIN(USED_MONTH) AS 처음_사용월, COUNT(USED_MONTH) AS 나온_달_수
        FROM CLN_SUBWAY_HOURLY_RIDERSHIP
        GROUP BY LINE_NAME, STATION_NAME
    )
    SELECT L.LINE_NAME, L.STATION_NAME, L.마지막_사용월, L.처음_사용월 , S.STATION_NAME AS 변경된_역명, S.처음_사용월 AS 변경된_역_처음_사용월
    FROM (
        SELECT LINE_NAME, STATION_NAME, 마지막_사용월, 처음_사용월
        FROM COMBINATION_MONTH
    ) L
    JOIN (
        SELECT LINE_NAME, STATION_NAME, 마지막_사용월, 처음_사용월
        FROM COMBINATION_MONTH
    ) S ON L.LINE_NAME = S.LINE_NAME AND S.처음_사용월 = TO_CHAR(ADD_MONTHS(TO_DATE(L.마지막_사용월,'YYYYMM'), 1), 'YYYYMM') AND (S.STATION_NAME LIKE L.STATION_NAME || '%')
    ORDER BY L.LINE_NAME, L.마지막_사용월;

    -- 형식: [호선] 사라진 역 → 바뀐 역 (바뀐 달) | 유형 | 근거 | 옛 이름 마지막 달 승차 합계 → 새 이름 첫 달 승차 합계
    -- [1호선] 청량리(지하) → 청량리(서울시립대입구) (201610) | 부역명 추가/변경 | 괄호 안 '지하'가 부역명으로 바뀜, 후보 1개 | 881,993 → 912,324
    -- [경원선] 동두천 중앙 → 동두천중앙 (201610) | 표기 변경 | 띄어쓰기만 다름 | 122,248 → 130,507
    -- [경원선] 청량리(지상) → 청량리(서울시립대입구) (201610) | 부역명 추가/변경 | 괄호 안 '지상'이 부역명으로 바뀜. 같은 달 후보 4개 중 나머지 3개는 다른 역의 짝 | 462,587 → 468,418
    -- [장항선] 쌍용동 → 쌍용(나사렛대) (201610) | 역명 변경 | '쌍용동'에서 '동'이 빠지고 부역명 추가. 후보 신창(순천향대)는 '신창'의 짝 | 89,499 → 95,114
    -- [2호선] 신천 → 잠실새내 (201612) | 역명 변경 | 후보 1개, 2016년 12월 개명 | 824,817 → 865,040
    -- [공항철도 1호선] 인천국제공항 → 인천공항1터미널 (201712) | 역명 변경 | 후보 1개, 제2터미널 개장에 맞춘 개명 | 511,171 → 568,634
    -- [경부선] 지제 → 평택지제 (202105) | 역명 변경 | 후보 1개, 앞에 '평택' 추가 | 82,389 → 83,554
    -- [경원선] 초성리 → 청산 (202401) | 역명 변경 | 후보 1개. 초성리는 2023년 12월 한 달만 존재(연장 개통 달) | 2,247 → 3,647
    -- [경의선] 화전 → 한국항공대 (202401) | 역명 변경 | 후보 1개 | 66,504 → 50,694
    -- [7호선] 뚝섬유원지 → 자양(뚝섬한강공원) (202403) | 역명 변경 | 후보 1개, 옛 역명이 부역명으로 남음 | 223,953 → 297,422
    -- [4호선] 당고개 → 불암산 (202504) | 역명 변경 | 후보 2개 중 삼각지(전쟁기념관)는 '삼각지'의 짝 | 293,249 → 295,175
    -- [4호선] 숙대입구(갈월) → 숙대입구(서울시교육청) (202608) | 부역명 추가/변경 | 부역명만 바뀜. 정책 시행(202604) 이후 변경 | 448,822 → 426,089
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
        WHERE 변경된_역명 LIKE 사라진_역 || '%'
    )
    SELECT A.LINE_NAME, A.사라진_역, A.변경된_역명 , A.처음_사용월 AS 사라진_역의_처음_사용월, A.마지막_사용월 AS 사라진_역의_마지막_사용월, A.변경된_역_처음_사용월
    FROM ALL_CANDIDATE A
    WHERE NOT EXISTS (
        SELECT 1
        FROM LIKE_CANDIDATE B
        WHERE B.LINE_NAME = A.LINE_NAME
        AND A.사라진_역 = B.사라진_역
    )
    ORDER BY 변경된_역_처음_사용월, A.LINE_NAME;












