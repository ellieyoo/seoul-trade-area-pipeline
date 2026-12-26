SELECT
  CAST(STDR_YYQU_CD AS STRING) AS yyqu_cd,
  CAST(TRDAR_CD AS STRING) AS trdar_cd,
  CAST(SVC_INDUTY_CD AS STRING) AS industry_cd,
  SVC_INDUTY_CD_NM AS industry_nm,
  CAST(THSMON_SELNG_AMT AS FLOAT64) AS avg_monthly_sales,
  CAST(THSMON_SELNG_CO AS FLOAT64) AS avg_monthly_sales_count

FROM {{ source('raw', 'raw_sales') }}

WHERE CAST(STDR_YYQU_CD AS STRING) = '20262'