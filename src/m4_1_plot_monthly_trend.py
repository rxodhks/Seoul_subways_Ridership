import os
import oracledb
import pandas as pd
import matplotlib.pyplot as plt

user = os.environ['ORACLE_USER']
password = os.environ['ORACLE_PASSWORD']
dsn = os.environ['ORACLE_DSN']

plt.rcParams['font.family'] = 'Malgun Gothic'

with oracledb.connect(user=user, password=password, dsn=dsn) as conn:
    df = pd.read_sql('SELECT * FROM V_MONTHLY_OVERALL_METRICS ORDER BY USED_MONTH', conn)
df['MONTH_DATE'] = pd.to_datetime(df['USED_MONTH'], format='%Y%m')
print(df.shape, df.tail(1).T)
plt.title('월별 전체 피크 비중')
plt.ylabel('피크 비중(%)')
plt.plot(df['MONTH_DATE'], df['TOTAL_PEAK_RATIO'])
plt.axvline(df.loc[df['POLICY_APPLIED_FLAG'] == 1, 'MONTH_DATE'].min(), color='red', linestyle='--', alpha=0.5, label='정책 시작')
plt.axvspan(df.loc[df['COVID_FLAG'] == 1, 'MONTH_DATE'].min() , df.loc[df['COVID_FLAG'] == 1, 'MONTH_DATE'].max(), color='gray', alpha=0.2, label='코로나 거리두기')
plt.legend()
plt.show()


plt.scatter(df.loc[df['COVID_FLAG'] == 1, 'WEEKDAY_RATIO'], df.loc[df['COVID_FLAG'] == 1, 'TOTAL_PEAK_RATIO'], color='orange' ,label='코로나 거리두기')
plt.scatter(df.loc[df['COVID_FLAG'] == 0, 'WEEKDAY_RATIO'], df.loc[df['COVID_FLAG'] == 0, 'TOTAL_PEAK_RATIO'], color='blue', label='그 외 기간' )
plt.legend()
plt.title('평일 비율에 따른 피크 비중')
plt.ylabel('피크 비중(%)')
plt.xlabel('평일 비율(%)')
print('코로나 거리두기 시기의 상관계수',df.loc[df['COVID_FLAG'] == 1, 'WEEKDAY_RATIO'].corr(df.loc[df['COVID_FLAG'] == 1, 'TOTAL_PEAK_RATIO']))
print('코로나 거리두기 시기 외의 상관계수',df.loc[df['COVID_FLAG'] == 0, 'WEEKDAY_RATIO'].corr(df.loc[df['COVID_FLAG'] == 0, 'TOTAL_PEAK_RATIO']))
plt.show()
