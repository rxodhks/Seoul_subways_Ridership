# SQL (Oracle AI Database 26ai)

RAW(원본 그대로) → 정제 → 기준 → 지표 순서로 실행한다. 폴더 번호가 실행 순서이다.

| 폴더 | 미션 | 내용 |
| --- | --- | --- |
| `01_raw/` | M1-1, M1-2 | RAW 테이블 DDL과 COMMENT, 적재 후 검증 쿼리 |
| `02_clean/` | M1-3 | 월 단위 중복 제거, 역명 매핑, UNPIVOT으로 long 형태 테이블 생성 |
| `03_reference/` | M1-3, M2 | 분석 범위·기간 기준 테이블과 누락 판정 뷰, 공휴일 테이블과 달력 뷰, 시간대 구분 기준 테이블 |
| `04_metrics/` | M3 | 피크 집중도, 시차 구간 비중 |

## 파일 목록

| 파일 | 미션 | 내용 |
| --- | --- | --- |
| `01_raw/m1_1_create_raw_table.sql` | M1-1, M1-2 | RAW 테이블 DDL, 테이블과 열의 COMMENT, 적재 후 파일 정보를 입력하는 UPDATE |
| `01_raw/m1_2_check_raw_load.sql` | M1-2 | 적재 검증 쿼리(전체 행 수, 사용월, 2026년 3월·7월 행 수, 승차 인원 합계, 파일 정보 NULL 건수) |
| `01_raw/m1_2_check_raw_nulls.sql` | M1-2 | 데이터 사전에서 열 목록을 조회하여 55개 열의 NULL 존재 여부를 검사하는 PL/SQL(DataGrip에서는 DBMS_OUTPUT을 활성화해야 결과가 출력됨) |
| `02_clean/m1_3_create_cln_table.sql` | M1-3-1 | 정제 테이블 DDL을 생성하는 메타 쿼리, `DROP TABLE IF EXISTS`, 실제로 실행한 CTAS 문장(M1-3-2의 재생성 문장으로 대체됨) |
| `02_clean/m1_3_check_cln_table.sql` | M1-3-1 | 정제 테이블 검증 쿼리(전체 행 수, 2026년 3월·7월 행 수, 52개 열 기준 완전 중복, 키 중복, RAW 대비 사용월별 행 수와 합계 차이) |
| `02_clean/m1_3_check_cln_nulls.sql` | M1-3-1 | 정제 테이블 52개 열의 NULL 존재 여부를 검사하는 PL/SQL |
| `02_clean/m1_3_recreate_cln_table_merged.sql` | M1-3-2 | `DROP TABLE IF EXISTS`, 완전 중복 제거와 경의선 분할 행 합산을 한 CTAS로 처리하는 정제 테이블 재생성 문장, 이 문장을 생성하는 메타 쿼리, 수치 열 2개짜리 축소판(주석), 테이블·열 COMMENT |
| `02_clean/m1_3_check_cln_merged.sql` | M1-3-2 | 경의선 분할 행 합산 후 검증 쿼리(전체 행 수, 키 중복, 48개 열 합계, 완전 중복을 제거한 RAW 대비 호선별 행 수와 합계 차이) |
| `02_clean/m1_3_find_station_name_changes.sql` | M1-3-3 | 역명 변경 후보 찾기(중간에 사라진·생긴 (호선, 역) 조합, 다음 달 새 역명과의 짝, LIKE로 잡히지 않는 12개 역을 찾는 NOT EXISTS 쿼리)와 12개 역의 판단 주석 |
| `02_clean/m1_3_create_station_name_map.sql` | M1-3-3 | 역명 매핑 테이블 DDL(PK, CHECK, NOT NULL), 714개 조합 INSERT, LIKE 후보 뷰와 65행 UPDATE, 남은 대상 28행 조회, 수동 판단용 승차 합계 조회, 수동 판단 12행과 연쇄 변경 1행 UPDATE, 연쇄 찾기 쿼리 |
| `02_clean/m1_3_update_station_name_map_manual.sql` | M1-3-3 | 호선명 변경 후보 찾기와 승차 합계 조회, 9호선2단계 5행 UPDATE(호선명 변경), 원래 이름으로 돌아온 상봉 후보 조회(`NOT EXISTS`), 상봉(시외버스터미널) 2행 UPDATE(부역명 삭제) |
| `02_clean/m1_3_check_station_name_map.sql` | M1-3-3 | 역명 매핑 검증 쿼리 6종(전체·유형별 행 수, 표준 조합 수, 연쇄 변경, 정제 테이블 JOIN 행 수, 매핑에 없는 행, 매핑 후 중복 그룹 수) |
| `02_clean/m1_3_create_cln_long_table.sql` | M1-3-4 | 정제 테이블을 UNPIVOT한 long 형태 테이블 CTAS(`DROP TABLE IF EXISTS`), (승차, 하차) 쌍 24개를 만드는 메타 쿼리, 테이블·열 COMMENT, 검증 쿼리(행 수, 합계, 키 중복) |
| `03_reference/m1_3_create_analysis_scope.sql` | M1-3 | 분석 범위 테이블(630행, 분석 포함 여부와 근거)과 정책 전후·코로나 거리두기 기간 테이블 DDL·INSERT(`DROP TABLE IF EXISTS`), 기간의 빈 시작·끝 달을 채우는 기간 뷰, 누락 판정 뷰 |
| `03_reference/m2_1_create_holiday_tables.sql` | M2-1, M2-2 | 공휴일 API 원본 테이블 DDL과 검증 쿼리 4종, API에 빠진 휴일을 넣는 보완 테이블 DDL·INSERT, 테이블·열 COMMENT |
| `03_reference/m2_3_create_holiday_view.sql` | M2-3 | 두 테이블을 합쳐 날짜당 한 행으로 만드는 휴일 뷰, COMMENT, 검증 쿼리 4종 |
| `03_reference/m2_4_create_calendar_views.sql` | M2-4, M2-5 | 하루 단위 달력 뷰, 월별 평일 비율 뷰, 검증 쿼리, COMMENT |
| `03_reference/m2_6_create_time_slot_category.sql` | M2-6 | 시간대 구분 기준 테이블 DDL(`DROP TABLE IF EXISTS`)과 24행 INSERT, COMMENT, 검증 쿼리 3종 |
| `04_metrics/m3_1_create_station_peak_view.sql` | M3-1 | 역별 월별 피크·시차 비중 뷰, 검증 쿼리 4종 |
| `04_metrics/m3_2_create_overall_metrics_view.sql` | M3-2 | 전체 역을 합친 월별 지표 뷰(평일 비율, 정책 시행 여부, 거리두기 기간 여부 포함), 검증 쿼리 4종. 뷰를 다시 만들면 COMMENT가 삭제되므로 `m3_3`도 다시 실행한다 |
| `04_metrics/m3_3_add_view_comments.sql` | M3 | 두 지표 뷰의 테이블·열 COMMENT |

SQL 파일은 DataGrip 콘솔에서 작성한 원문을 수정하지 않고 옮겼다. 단, `m3_3_add_view_comments.sql`은 콘솔을 거치지 않고 저장소에 바로 추가했다.

## 파일 이름 규칙

`m{미션}_{순번}_{동사}_{대상}.sql` (예: `m1_1_create_raw_table.sql`, `m1_2_check_raw_load.sql`)

## 작성 원칙

- 여러 번 실행해도 같은 결과가 나오도록 작성한다(객체 생성 전에 존재 여부를 처리).
- 기간, 시간대 같은 기준값은 쿼리에 직접 입력하지 않고 기준 테이블에서 조회한다.
- 단계마다 검증 쿼리(행 수, NULL, 중복, JOIN 전후 행 수)를 함께 작성한다.
- 주석에는 무엇(What)보다 왜(Why)를 작성한다.
