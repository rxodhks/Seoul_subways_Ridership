CREATE TABLE raw_subway_hourly_ridership (
    used_month VARCHAR2(6),
    line_name VARCHAR2(30 CHAR),
    station_name VARCHAR2(50 CHAR),
    BOARD_0405 NUMBER,
    ALIGHT_0405 NUMBER,
    BOARD_0506 NUMBER,
    ALIGHT_0506 NUMBER,
    BOARD_0607 NUMBER,
    ALIGHT_0607 NUMBER,
    BOARD_0708 NUMBER,
    ALIGHT_0708 NUMBER,
    BOARD_0809 NUMBER,
    ALIGHT_0809 NUMBER,
    BOARD_0910 NUMBER,
    ALIGHT_0910 NUMBER,
    BOARD_1011 NUMBER,
    ALIGHT_1011 NUMBER,
    BOARD_1112 NUMBER,
    ALIGHT_1112 NUMBER,
    BOARD_1213 NUMBER,
    ALIGHT_1213 NUMBER,
    BOARD_1314 NUMBER,
    ALIGHT_1314 NUMBER,
    BOARD_1415 NUMBER,
    ALIGHT_1415 NUMBER,
    BOARD_1516 NUMBER,
    ALIGHT_1516 NUMBER,
    BOARD_1617 NUMBER,
    ALIGHT_1617 NUMBER,
    BOARD_1718 NUMBER,
    ALIGHT_1718 NUMBER,
    BOARD_1819 NUMBER,
    ALIGHT_1819 NUMBER,
    BOARD_1920 NUMBER,
    ALIGHT_1920 NUMBER,
    BOARD_2021 NUMBER,
    ALIGHT_2021 NUMBER,
    BOARD_2122 NUMBER,
    ALIGHT_2122 NUMBER,
    BOARD_2223 NUMBER,
    ALIGHT_2223 NUMBER,
    BOARD_2324 NUMBER,
    ALIGHT_2324 NUMBER,
    BOARD_0001 NUMBER,
    ALIGHT_0001 NUMBER,
    BOARD_0102 NUMBER,
    ALIGHT_0102 NUMBER,
    BOARD_0203 NUMBER,
    ALIGHT_0203 NUMBER,
    BOARD_0304 NUMBER,
    ALIGHT_0304 NUMBER,
    src_work_date VARCHAR2(8),
    load_file_path VARCHAR2(500 CHAR),
    load_file_name VARCHAR2(200 CHAR),
    loaded_at DATE DEFAULT SYSDATE
);

-- COMMENT ON TABLE 테이블명 IS '테이블 설명';
COMMENT ON TABLE raw_subway_hourly_ridership IS
'[RAW] 서울 열린데이터광장 OA-12252 원본 그대로 적재. 1행 = 사용월 x 호선 x 역. 매월 갱신. 원본 중복(예: 2026-03, 2026-07) 포함 - 분석 시 정제 테이블 사용';

COMMENT ON COLUMN raw_subway_hourly_ridership.used_month IS '사용월(YYYYMM, 원본 문자 그대로)';
COMMENT ON COLUMN raw_subway_hourly_ridership.line_name IS '호선명(원본 표기, 예: 1호선, 경부선)';
COMMENT ON COLUMN raw_subway_hourly_ridership.station_name IS '지하철역(원본 표기, 괄호 부역명 포함)';
COMMENT ON COLUMN raw_subway_hourly_ridership.src_work_date IS '제공기관 작업일자(YYYYMMDD, 원본 문자 그대로)';
COMMENT ON COLUMN raw_subway_hourly_ridership.load_file_path IS '적재한 원본 파일 경로';
COMMENT ON COLUMN raw_subway_hourly_ridership.load_file_name IS '적재한 원본 파일명';
COMMENT ON COLUMN raw_subway_hourly_ridership.loaded_at IS '적재 일시(자동 입력)';

COMMENT ON COLUMN raw_subway_hourly_ridership.BOARD_0405 IS '04시-05시 승차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.ALIGHT_0405 IS '04시-05시 하차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.BOARD_0506 IS '05시-06시 승차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.ALIGHT_0506 IS '05시-06시 하차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.BOARD_0607 IS '06시-07시 승차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.ALIGHT_0607 IS '06시-07시 하차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.BOARD_0708 IS '07시-08시 승차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.ALIGHT_0708 IS '07시-08시 하차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.BOARD_0809 IS '08시-09시 승차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.ALIGHT_0809 IS '08시-09시 하차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.BOARD_0910 IS '09시-10시 승차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.ALIGHT_0910 IS '09시-10시 하차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.BOARD_1011 IS '10시-11시 승차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.ALIGHT_1011 IS '10시-11시 하차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.BOARD_1112 IS '11시-12시 승차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.ALIGHT_1112 IS '11시-12시 하차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.BOARD_1213 IS '12시-13시 승차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.ALIGHT_1213 IS '12시-13시 하차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.BOARD_1314 IS '13시-14시 승차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.ALIGHT_1314 IS '13시-14시 하차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.BOARD_1415 IS '14시-15시 승차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.ALIGHT_1415 IS '14시-15시 하차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.BOARD_1516 IS '15시-16시 승차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.ALIGHT_1516 IS '15시-16시 하차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.BOARD_1617 IS '16시-17시 승차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.ALIGHT_1617 IS '16시-17시 하차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.BOARD_1718 IS '17시-18시 승차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.ALIGHT_1718 IS '17시-18시 하차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.BOARD_1819 IS '18시-19시 승차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.ALIGHT_1819 IS '18시-19시 하차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.BOARD_1920 IS '19시-20시 승차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.ALIGHT_1920 IS '19시-20시 하차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.BOARD_2021 IS '20시-21시 승차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.ALIGHT_2021 IS '20시-21시 하차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.BOARD_2122 IS '21시-22시 승차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.ALIGHT_2122 IS '21시-22시 하차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.BOARD_2223 IS '22시-23시 승차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.ALIGHT_2223 IS '22시-23시 하차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.BOARD_2324 IS '23시-24시 승차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.ALIGHT_2324 IS '23시-24시 하차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.BOARD_0001 IS '00시-01시 승차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.ALIGHT_0001 IS '00시-01시 하차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.BOARD_0102 IS '01시-02시 승차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.ALIGHT_0102 IS '01시-02시 하차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.BOARD_0203 IS '02시-03시 승차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.ALIGHT_0203 IS '02시-03시 하차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.BOARD_0304 IS '03시-04시 승차인원';
COMMENT ON COLUMN raw_subway_hourly_ridership.ALIGHT_0304 IS '03시-04시 하차인원';


UPDATE RAW_SUBWAY_HOURLY_RIDERSHIP
SET LOAD_FILE_PATH = 'C:\Claude_Project\seoul_subways_Ridership_info'
WHERE LOAD_FILE_PATH IS NULL;


UPDATE RAW_SUBWAY_HOURLY_RIDERSHIP
SET LOAD_FILE_NAME = 'Seoul_Subways_Ridership_info(original).csv'
WHERE LOAD_FILE_NAME IS NULL;