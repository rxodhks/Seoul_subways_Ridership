# SQL (Oracle AI Database 26ai)

RAW(받은 그대로) → 정제 → 기준 → 지표 순서로 실행한다. 폴더 번호가 실행 순서다.

| 폴더 | 미션 | 내용 |
|---|---|---|
| `01_raw/` | M1-1, M1-2 | RAW 테이블 DDL·COMMENT, 적재 후 검증 쿼리 |
| `02_clean/` | M1-3 | 월 전체 중복 제거, 역명 매핑, UNPIVOT long 테이블 |
| `03_reference/` | M2 | 달력 테이블, 시간대 구분 기준 테이블 |
| `04_metrics/` | M3 | 피크 집중도, 시차 구간 비중 |

## 파일 목록

| 파일 | 미션 | 내용 |
|---|---|---|
| `01_raw/m1_1_create_raw_table.sql` | M1-1, M1-2 | RAW 테이블 DDL, 테이블·열 COMMENT, 적재 후 파일 정보 UPDATE |
| `01_raw/m1_2_check_raw_load.sql` | M1-2 | 적재 검증 쿼리(행 수, 사용월, 3·7월 행 수, 승차 합계, 파일 정보 NULL) |
| `01_raw/m1_2_check_raw_nulls.sql` | M1-2 | 데이터 사전에서 열 목록을 읽어 55열의 NULL 여부를 검사하는 PL/SQL(DataGrip에서는 DBMS_OUTPUT을 켜야 출력됨) |

파일은 DataGrip 콘솔에서 작성한 원문 그대로 옮겼다.

## 파일 이름 규칙

`m{미션}_{순번}_{동사}_{대상}.sql` (예: `m1_1_create_raw_table.sql`, `m1_2_check_raw_load.sql`)

## 작성 원칙

- 다시 실행해도 같은 결과가 나오게 작성한다(생성 전 존재 여부 처리).
- 기간·시간대 같은 기준값은 하드코딩하지 않고 기준 테이블을 쓴다.
- 단계마다 검증 쿼리(행 수, NULL, 중복, JOIN 전후 행 수)를 함께 둔다.
- 주석에는 무엇(What)보다 "왜(Why)"를 작성한다.
