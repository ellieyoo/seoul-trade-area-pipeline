SELECT
  CAST(TRDAR_CD AS STRING) AS trdar_cd,
  TRDAR_CD_NM AS trdar_nm,
  SIGNGU_CD_NM AS gu_nm,
  ADSTRD_CD_NM AS dong_nm

FROM {{ source('raw', 'raw_stor') }}