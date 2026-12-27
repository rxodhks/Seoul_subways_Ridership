# 노트북 (Python)

| 파일(예정) | 미션 | 내용 |
| --- | --- | --- |
| `02_station_clusters.ipynb` | M5 | k-means 군집으로 역 유형 분류, 유형별 효과 분석 |
| `03_sensitivity.ipynb` | M6 | 고유가 시기 등을 기준으로 한 민감도 분석, 타당성 점검 |

M4의 중단 시계열 분석과 플라세보 검증은 노트북 대신 스크립트(`src/m4_1_plot_monthly_trend.py`, `src/m4_2_fit_its_models.py`)로 작성했다.

입력 데이터는 `data/processed/` 폴더의 파일(DB에서 추출한 파일)을 사용하고, 그림은 `reports/figures/` 폴더에 저장한다.
