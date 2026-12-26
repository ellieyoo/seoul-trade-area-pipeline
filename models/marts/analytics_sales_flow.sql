{{ config(materialized='table') }}

-- 분석 질문
-- 2026년 2분기, 유동인구가 많은 상권일수록
-- 추정매출도 높을까?

WITH sales_agg AS (
  SELECT
    yyqu_cd,
    trdar_cd,

    SUM(avg_monthly_sales) AS avg_monthly_sales,
    SUM(avg_monthly_sales_count) AS avg_monthly_sales_count

  FROM {{ ref('stg_sales') }}

  GROUP BY
    yyqu_cd,
    trdar_cd
)

SELECT
  sa.yyqu_cd,
  sa.trdar_cd,
  m.trdar_nm,
  m.gu_nm,
  m.dong_nm,

  f.total_flow,

  sa.avg_monthly_sales,
  sa.avg_monthly_sales_count,

  SAFE_DIVIDE(
    sa.avg_monthly_sales,
    f.total_flow
  ) AS sales_per_flow,

  RANK() OVER (
    PARTITION BY sa.yyqu_cd
    ORDER BY f.total_flow DESC
  ) AS flow_rank,

  RANK() OVER (
    PARTITION BY sa.yyqu_cd
    ORDER BY sa.avg_monthly_sales DESC
  ) AS sales_rank

FROM sales_agg AS sa

INNER JOIN {{ ref('stg_flow') }} AS f
  ON sa.yyqu_cd = f.yyqu_cd
  AND sa.trdar_cd = f.trdar_cd

INNER JOIN {{ ref('stg_stor_master') }} AS m
  ON sa.trdar_cd = m.trdar_cd