# 서울시 상권분석 데이터 파이프라인

서울시 상권분석서비스(공공데이터)를 수집해 GCS → BigQuery → dbt → Looker Studio로
이어지는 데이터 파이프라인을 구축한 프로젝트입니다.

## 파이프라인 흐름

1. **데이터 수집**: `scripts/seoul_collect.py`로 서울 열린데이터광장 API에서
   상권 영역/추정매출/점포/유동인구 데이터를 JSON으로 조회해 CSV로 저장
2. **적재**: 수집한 CSV를 GCS(Google Cloud Storage)에 업로드
3. **웨어하우스**: GCS 데이터를 BigQuery 테이블로 로드
4. **변환**: dbt로 staging → marts 모델을 구성해 분석 가능한 형태로 변환
   (`models/staging/`, `models/marts/`)
5. **시각화**: BigQuery 분석 결과를 Looker Studio 대시보드로 시각화
   → [Looker Studio 대시보드 링크](https://datastudio.google.com/reporting/34016b57-5b7e-4978-8905-ae4fcea7f996)

## 폴더 구조

- `scripts/` — 공공데이터 API 수집 스크립트
- `sql/` — 분석용 쿼리
- `models/staging/` — 원본 데이터 정제 모델
- `models/marts/` — 분석 집계 모델
- `notebooks/` — 탐색적 분석 노트북

## 사용한 데이터

서울 열린데이터광장 "서울시 상권분석서비스" ([출처 링크](https://data.seoul.go.kr))
