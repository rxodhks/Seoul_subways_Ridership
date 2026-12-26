import os
import oracledb
import pandas as pd
import matplotlib.pyplot as plt
import statsmodels.formula.api as smf


user = os.environ['ORACLE_USER']
password = os.environ['ORACLE_PASSWORD']
dsn = os.environ['ORACLE_DSN']

plt.rcParams['font.family'] = 'Malgun Gothic'

with oracledb.connect(user=user, password=password, dsn=dsn) as conn:
    df = pd.read_sql('SELECT * FROM V_MONTHLY_OVERALL_METRICS ORDER BY USED_MONTH', conn)

df['TIME_INDEX'] = range(1, len(df) + 1)
df['MONTH'] = df['USED_MONTH'].str[4:6]
df['YEAR'] = df['USED_MONTH'].str[0:4]
df['MONTH_DATE'] = pd.to_datetime(df['USED_MONTH'], format='%Y%m')
df['FAKE_POLICY_FLAG'] = (df['USED_MONTH'] >= '202504').astype(int)
df_after = df[df['USED_MONTH'] >= '202205']
df_placebo = df[df['USED_MONTH'] <= '202603']
df_after_placebo = df_placebo[df_placebo['USED_MONTH'] >= '202205']

print(df.groupby('YEAR')['TOTAL_PEAK_RATIO'].mean())




result1 = smf.ols('TOTAL_PEAK_RATIO ~ TIME_INDEX + POLICY_APPLIED_FLAG', data=df).fit()
print(result1.summary())
result2 = smf.ols('TOTAL_PEAK_RATIO ~ TIME_INDEX + POLICY_APPLIED_FLAG + COVID_FLAG', data=df).fit()
print(result2.params)
result3 = smf.ols('TOTAL_PEAK_RATIO ~ TIME_INDEX + WEEKDAY_RATIO + POLICY_APPLIED_FLAG + COVID_FLAG', data=df).fit()
print(result3.params)
result4 = smf.ols('TOTAL_PEAK_RATIO ~ TIME_INDEX + WEEKDAY_RATIO + POLICY_APPLIED_FLAG + COVID_FLAG + C(MONTH)', data=df).fit()
print(result4.params )
print(result4.conf_int(),'\n')

result5 = smf.ols('TOTAL_PEAK_RATIO ~ TIME_INDEX + WEEKDAY_RATIO + POLICY_APPLIED_FLAG + C(MONTH)', data=df_after).fit()
print(result5.params)
print(result5.conf_int(),'\n')

result6 = smf.ols('TOTAL_PEAK_RATIO ~ TIME_INDEX + WEEKDAY_RATIO + FAKE_POLICY_FLAG + COVID_FLAG + C(MONTH)', data=df_placebo).fit()
print(result6.params )
print(result6.conf_int(),'\n')

result7 = smf.ols('TOTAL_PEAK_RATIO ~ TIME_INDEX + WEEKDAY_RATIO + FAKE_POLICY_FLAG + C(MONTH)', data=df_after_placebo).fit()
print(result7.params )
print(result7.conf_int(),'\n')

result8 = smf.ols('TOTAL_STAGGERED_RATIO ~ TIME_INDEX + WEEKDAY_RATIO + POLICY_APPLIED_FLAG + C(MONTH)', data=df_after).fit()
print(result8.params)
print(result8.conf_int(),'\n')

result9 = smf.ols('TOTAL_STAGGERED_RATIO ~ TIME_INDEX + WEEKDAY_RATIO + FAKE_POLICY_FLAG + C(MONTH)', data=df_after_placebo).fit()
print(result9.params )
print(result9.conf_int(),'\n')

plt.plot(df['MONTH_DATE'], df['TOTAL_PEAK_RATIO'], label = '실제', color='gray')
plt.title('실제 피크 비중과 모형별 예상 비교')
plt.ylabel('피크 비중(%)')
plt.xlabel('날짜')
plt.plot(df['MONTH_DATE'], result4.fittedvalues, label='모형 4 예상')
plt.plot(df_after['MONTH_DATE'], result5.fittedvalues, label='모형 5 예상')
plt.legend()
plt.show()
