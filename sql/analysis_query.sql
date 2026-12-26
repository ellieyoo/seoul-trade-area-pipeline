-- 분석 질문: 2026년 2분기, 유동인구가 많은 상권일수록 실제 추정매출도 높을까?

-- ⚠ 타입 통일: GCS 로드 시 스키마 자동 감지가 코드성 컬럼(TRDAR_CD,
-- SVC_INDUTY_CD, STDR_YYQU_CD)을 테이블마다 INT64/STRING으로
-- 다르게 인식할 수 있어서, 조인·비교 전에 모두 STRING으로
-- 강제 변환(SAFE_CAST)한다.

WITH sales_by_area AS (
  SELECT
    SAFE_CAST(STDR_YYQU_CD AS STRING) AS quarter,
    SAFE_CAST(TRDAR_CD AS STRING) AS trade_area_code,

    -- 상권별 전체 업종의 월평균 추정매출 합계
    SUM(THSMON_SELNG_AMT) AS avg_monthly_sales,

    -- 상권별 전체 업종의 매출건수 합계
    SUM(THSMON_SELNG_CO) AS avg_monthly_sales_count

  FROM `mission17-yoojungeun.mission17.raw_sales`

  WHERE SAFE_CAST(STDR_YYQU_CD AS STRING) = '20262'

  GROUP BY
    quarter,
    trade_area_code
)

SELECT
  sa.quarter,
  sa.trade_area_code,
  m.TRDAR_CD_NM,
  m.SIGNGU_CD_NM,
  m.ADSTRD_CD_NM,
  f.TOT_FLPOP_CO,
  sa.avg_monthly_sales,
  sa.avg_monthly_sales_count

FROM sales_by_area AS sa
  INNER JOIN `mission17-yoojungeun.mission17.raw_flow` AS f
    ON sa.trade_area_code = SAFE_CAST(f.TRDAR_CD AS STRING)
    AND sa.quarter = SAFE_CAST(f.STDR_YYQU_CD AS STRING)
  INNER JOIN `mission17-yoojungeun.mission17.raw_stor` AS m
    ON sa.trade_area_code = SAFE_CAST(m.TRDAR_CD AS STRING)

ORDER BY
  TOT_FLPOP_CO DESC
;