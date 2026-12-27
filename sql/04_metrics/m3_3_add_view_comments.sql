-- 역별 월별 지표
COMMENT ON TABLE V_MONTHLY_STATION_PEAK_RATIO IS
    '역별 월별 피크·시차 비중 뷰. 한 행 = 사용월 × 표준 호선 × 표준 역. 하루 24개 구간의 승차 인원을 REF_TIME_SLOT_CATEGORY로 구분해 집계함. 비중은 승차가 이루어진 시간대의 구성이며 열차 혼잡도가 아님. 승차 인원이 매우 적은 역은 비중이 크게 흔들리므로 해석에 주의.';
COMMENT ON COLUMN V_MONTHLY_STATION_PEAK_RATIO.USED_MONTH IS
    '사용월(YYYYMM 문자열).';
COMMENT ON COLUMN V_MONTHLY_STATION_PEAK_RATIO.STD_LINE_NAME IS
    '표준 호선명. REF_STATION_NAME_MAP에서 연결한 마지막 사용월 기준 이름.';
COMMENT ON COLUMN V_MONTHLY_STATION_PEAK_RATIO.STD_STATION_NAME IS
    '표준 역명. REF_STATION_NAME_MAP에서 연결한 마지막 사용월 기준 이름.';
COMMENT ON COLUMN V_MONTHLY_STATION_PEAK_RATIO.TOTAL_BOARD_CNT IS
    '하루 24개 구간 전체의 월 승차 인원. 모든 비중의 분모.';
COMMENT ON COLUMN V_MONTHLY_STATION_PEAK_RATIO.PEAK_MORNING_BOARD_CNT IS
    '출근 피크(07~09시) 승차 인원.';
COMMENT ON COLUMN V_MONTHLY_STATION_PEAK_RATIO.PEAK_EVENING_BOARD_CNT IS
    '퇴근 피크(17~19시) 승차 인원.';
COMMENT ON COLUMN V_MONTHLY_STATION_PEAK_RATIO.STAGGERED_MORNING_BOARD_CNT IS
    '출근 시차(09~10시) 승차 인원.';
COMMENT ON COLUMN V_MONTHLY_STATION_PEAK_RATIO.STAGGERED_EVENING_BOARD_CNT IS
    '퇴근 시차(16~17시, 19~20시) 승차 인원.';
COMMENT ON COLUMN V_MONTHLY_STATION_PEAK_RATIO.PEAK_MORNING_RATIO IS
    '출근 피크 비중(%). 출근 피크 승차 인원 / 전체 승차 인원 * 100, 소수 넷째 자리로 반올림.';
COMMENT ON COLUMN V_MONTHLY_STATION_PEAK_RATIO.PEAK_EVENING_RATIO IS
    '퇴근 피크 비중(%). 퇴근 피크 승차 인원 / 전체 승차 인원 * 100, 소수 넷째 자리로 반올림.';
COMMENT ON COLUMN V_MONTHLY_STATION_PEAK_RATIO.PEAK_RATIO IS
    '피크 집중도(%). (출근 피크 + 퇴근 피크 승차 인원) / 전체 승차 인원 * 100, 소수 넷째 자리로 반올림. 여러 역이나 달을 합칠 때는 비중을 평균하지 말고 인원을 합한 뒤 다시 계산.';
COMMENT ON COLUMN V_MONTHLY_STATION_PEAK_RATIO.STAGGERED_MORNING_RATIO IS
    '출근 시차 비중(%). 출근 시차 승차 인원 / 전체 승차 인원 * 100, 소수 넷째 자리로 반올림.';
COMMENT ON COLUMN V_MONTHLY_STATION_PEAK_RATIO.STAGGERED_EVENING_RATIO IS
    '퇴근 시차 비중(%). 퇴근 시차 승차 인원 / 전체 승차 인원 * 100, 소수 넷째 자리로 반올림.';
COMMENT ON COLUMN V_MONTHLY_STATION_PEAK_RATIO.STAGGERED_RATIO IS
    '시차 구간 비중(%). (출근 시차 + 퇴근 시차 승차 인원) / 전체 승차 인원 * 100, 소수 넷째 자리로 반올림. 05:30~06:30은 포함하지 않음.';

-- 전체 월별 지표
COMMENT ON TABLE V_MONTHLY_OVERALL_METRICS IS
    '전체 역을 합친 월별 지표 뷰. 한 행 = 한 달. 역별 비중의 평균이 아니라 V_MONTHLY_STATION_PEAK_RATIO의 인원을 월별로 합한 뒤 비중을 계산함. 중단 시계열 분석(ITS)의 입력 데이터.';
COMMENT ON COLUMN V_MONTHLY_OVERALL_METRICS.USED_MONTH IS
    '사용월(YYYYMM 문자열). 이 뷰에서 유일함.';
COMMENT ON COLUMN V_MONTHLY_OVERALL_METRICS.WEEKDAY_RATIO IS
    '평일 비율(%). V_MONTHLY_WEEKDAY_RATIO에서 가져옴. 달마다 평일 수가 다른 효과를 보정하는 데 사용.';
COMMENT ON COLUMN V_MONTHLY_OVERALL_METRICS.TOTAL_BOARD_CNT IS
    '전체 역의 월 승차 인원. 모든 비중의 분모.';
COMMENT ON COLUMN V_MONTHLY_OVERALL_METRICS.TOTAL_PEAK_RATIO IS
    '전체 피크 집중도(%). 07~09시와 17~19시 승차 인원의 합 / 전체 승차 인원 * 100, 소수 넷째 자리로 반올림.';
COMMENT ON COLUMN V_MONTHLY_OVERALL_METRICS.TOTAL_STAGGERED_RATIO IS
    '전체 시차 구간 비중(%). 09~10시, 16~17시, 19~20시 승차 인원의 합 / 전체 승차 인원 * 100, 소수 넷째 자리로 반올림.';
COMMENT ON COLUMN V_MONTHLY_OVERALL_METRICS.PEAK_MORNING_RATIO IS
    '출근 피크(07~09시) 비중(%). 소수 넷째 자리로 반올림.';
COMMENT ON COLUMN V_MONTHLY_OVERALL_METRICS.PEAK_EVENING_RATIO IS
    '퇴근 피크(17~19시) 비중(%). 소수 넷째 자리로 반올림.';
COMMENT ON COLUMN V_MONTHLY_OVERALL_METRICS.STAGGERED_MORNING_RATIO IS
    '출근 시차(09~10시) 비중(%). 소수 넷째 자리로 반올림.';
COMMENT ON COLUMN V_MONTHLY_OVERALL_METRICS.STAGGERED_EVENING_RATIO IS
    '퇴근 시차(16~17시, 19~20시) 비중(%). 소수 넷째 자리로 반올림.';
COMMENT ON COLUMN V_MONTHLY_OVERALL_METRICS.POLICY_APPLIED_FLAG IS
    '정책 시행 여부. 1 = 시행 후 기간의 시작 달부터, 0 = 그 이전. 시작 달은 V_PERIOD_AUTO_FILL의 POST 기간에서 가져옴.';
COMMENT ON COLUMN V_MONTHLY_OVERALL_METRICS.COVID_FLAG IS
    '코로나 거리두기 기간 여부. 1 = 기간에 포함되는 달, 0 = 그 외. 시작 달과 끝 달은 V_PERIOD_AUTO_FILL의 COVID 기간에서 가져옴. 분석에서 이 기간의 비중 수준 차이를 보정하는 데 사용.';
