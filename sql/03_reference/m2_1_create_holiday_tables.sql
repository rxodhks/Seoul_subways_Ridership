CREATE TABLE RAW_HOLIDAYS_FROM_API (
    DATE_KIND VARCHAR2(10 CHAR),
    DATE_NAME VARCHAR2(50 CHAR),
    IS_HOLIDAY CHAR(1 CHAR),
    LOC_DATE VARCHAR2(8 CHAR),
    SEQ NUMBER
);

COMMENT ON TABLE RAW_HOLIDAYS_FROM_API IS
    '한국천문연구원 특일 정보 API(getRestDeInfo, 공휴일 정보 조회) 응답 원본. 2015~2026년, 2026-12-21 수집(holidays_2015_2026.csv). 한 행 = 휴일 한 건. 같은 날짜에 휴일이 겹치면 여러 행(예: 2017-10-03 개천절·추석)이므로 날짜는 유일하지 않음. 수정하지 않고 받은 그대로 보존하며, 누락 보완과 날짜별 병합은 다음 단계에서 함.';

COMMENT ON COLUMN RAW_HOLIDAYS_FROM_API.DATE_KIND IS
    'API 항목 dateKind(특일 종류 코드). 01 = 국경일·공휴일. 앞의 0을 지키려고 문자로 저장.';
COMMENT ON COLUMN RAW_HOLIDAYS_FROM_API.DATE_NAME IS
    'API 항목 dateName(휴일 이름). 같은 휴일도 연도마다 표기가 다를 수 있음(예: 신정 / 1월1일).';
COMMENT ON COLUMN RAW_HOLIDAYS_FROM_API.IS_HOLIDAY IS
    'API 항목 isHoliday(공공기관 휴일 여부, Y/N). 이 기능은 휴일만 돌려주므로 현재 모든 값이 Y.';
COMMENT ON COLUMN RAW_HOLIDAYS_FROM_API.LOC_DATE IS
    'API 항목 locdate(휴일 날짜, YYYYMMDD). RAW에서는 원본 문자열로 보존하고 DATE 변환은 정제 단계에서 함.';
COMMENT ON COLUMN RAW_HOLIDAYS_FROM_API.SEQ IS
    'API 항목 seq(순번). 같은 날짜 안에서 휴일을 구분하는 번호로 API가 붙인 값.';

COMMIT;

-- 전체 행 수 221행
SELECT COUNT(*) FROM RAW_HOLIDAYS_FROM_API;

-- 연도별 행 수
SELECT SUBSTR(LOC_DATE,1,4) AS YEAR, COUNT(*) AS yearly_row_count FROM RAW_HOLIDAYS_FROM_API GROUP BY SUBSTR(LOC_DATE,1,4) ORDER BY SUBSTR(LOC_DATE,1,4);

-- 같은 날짜가 두 번 나오는 날
SELECT LOC_DATE, COUNT(*) AS DUPLICATED_CNT FROM RAW_HOLIDAYS_FROM_API GROUP BY LOC_DATE HAVING COUNT(*) > 1;

-- 한글 깨짐 분석
SELECT
    COUNT(*) AS total_row_cnt,
    COUNT(CASE
        WHEN INSTR(DATE_NAME, UNISTR('\FFFD')) > 0
          OR INSTR(DATE_NAME, '?') > 0
        THEN 1
    END) AS broken_row_cnt,
    COUNT(CASE
        WHEN REGEXP_LIKE(DATE_NAME, '[^가-힣ㄱ-ㅎㅏ-ㅣa-zA-Z0-9 .(),/-]')
        THEN 1
    END) AS unexpected_char_row_cnt
FROM RAW_HOLIDAYS_FROM_API;


CREATE TABLE REF_HOLIDAYS_MANUAL_SUPPLEMENT (
    DATE_NAME VARCHAR2(50 CHAR) NOT NULL,
    LOC_DATE VARCHAR2(8 CHAR),
    REASON_ADDED VARCHAR2(500 CHAR) NOT NULL,
    SOURCE VARCHAR2(1000 CHAR) NOT NULL,

    CONSTRAINT REF_HOLIDAYS_MANUAL_SUPPLEMENT_LOCDATE_PK PRIMARY KEY (LOC_DATE)
);

COMMENT ON TABLE REF_HOLIDAYS_MANUAL_SUPPLEMENT IS
    '공공데이터(특일 정보 API) 응답에 빠진 휴일을 사람이 확인해 직접 보완하는 테이블. 한 행 = 보완한 휴일 하루. API 원본(RAW_HOLIDAYS_FROM_API)은 수정하지 않고, 공휴일 기준을 만들 때 두 테이블을 합침. 빠진 날이 새로 발견되면 이 테이블에 행을 추가함.';

COMMENT ON COLUMN REF_HOLIDAYS_MANUAL_SUPPLEMENT.DATE_NAME IS
    '보완한 휴일 이름(예: 임시공휴일(광복 70주년)).';
COMMENT ON COLUMN REF_HOLIDAYS_MANUAL_SUPPLEMENT.LOC_DATE IS
    '보완한 휴일 날짜(YYYYMMDD 문자열). API 테이블 LOC_DATE와 같은 형식으로 맞춰 두 테이블을 합칠 수 있게 함. 날짜당 한 행(PK).';
COMMENT ON COLUMN REF_HOLIDAYS_MANUAL_SUPPLEMENT.REASON_ADDED IS
    '직접 보완한 이유(예: 2026-12-21 수집한 API 응답에 없음).';
COMMENT ON COLUMN REF_HOLIDAYS_MANUAL_SUPPLEMENT.SOURCE IS
    '이 날이 휴일이라는 근거 자료(기사·정부 발표 등의 이름, 날짜, 주소).';

COMMIT;

INSERT INTO REF_HOLIDAYS_MANUAL_SUPPLEMENT (DATE_NAME, LOC_DATE, REASON_ADDED, SOURCE)
VALUES ('임시공휴일(광복 70주년)', '20150814', '2015-08-14는 정부가 광복 70주년 임시공휴일로 지정했으나, 2026-12-21 수집한 특일 정보 API(getRestDeInfo) 응답에 없음', '인사혁신처 보도참고자료, 2015-08-05, 14일 임시공휴일 지정관련 보도참고자료, https://www.mpm.go.kr/mpm/comm/newsPress/newsPressRelease/?boardId=bbs_0000000000000029&mode=view&cntId=874');

COMMIT;

SELECT COUNT(*) FROM REF_HOLIDAYS_MANUAL_SUPPLEMENT;
SELECT COUNT(*) FROM RAW_HOLIDAYS_FROM_API WHERE LOC_DATE = '20150814';