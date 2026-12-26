import os

import requests
from urllib.parse import unquote
from pathlib import Path
import pandas as pd
key = unquote(os.environ["DATA_GO_KR_KEY"])

url = "https://apis.data.go.kr/B090041/openapi/service/SpcdeInfoService/getRestDeInfo"
params = {"ServiceKey":key, "_type":"json", "numOfRows":100}

rows = []
try :
    for year in range(2015,2027):
        params["solYear"] = year
        r = requests.get(url, params=params, timeout=10)
        r.raise_for_status()
        data = r.json()
        items = data['response']['body']['items']['item']
        if data['response']['body']['totalCount'] != len(items) :
            raise ValueError(f"{data['response']['body']['totalCount']}, {len(items)}, {year}년도에서 잘림")
        rows.extend(items)
except requests.exceptions.HTTPError as e:
    raise RuntimeError(f"상태코드 : {e.response.status_code}\n서버 응답 본문 : {e.response.text}")
print(rows)
print(len(rows))


table_rows = pd.DataFrame(rows)
print(table_rows.shape)
output_path = Path(__file__).resolve().parent / "holidays_2015_2026.csv"
table_rows.to_csv(output_path, index=False, encoding='utf-8-sig')
