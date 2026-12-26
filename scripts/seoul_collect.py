"""서울시 상권분석서비스 네 종류를 JSON으로 조회해 서비스별 CSV로 저장한다."""

import csv
import time
from getpass import getpass
from pathlib import Path
import requests

BASE_URL = "http://openapi.seoul.go.kr:8088"
QUARTER = "20262"
PAGE_SIZE = 1000
DATA_DIR = Path(__file__).resolve().parent.parent / "data" / "raw"
SERVICES = {
    "영역-상권": ("TbgisTrdarRelm", None, "master.csv"),
    "추정매출-상권": ("VwsmTrdarSelngQq", QUARTER, f"sales_{QUARTER}.csv"),
    "점포-상권": ("VwsmTrdarStorQq", QUARTER, f"stores_{QUARTER}.csv"),
    "유동인구-상권": ("VwsmTrdarFlpopQq", QUARTER, f"flow_{QUARTER}.csv"),
}


def fetch_page(key, service, quarter, start, end):
    url = f"{BASE_URL}/{key}/json/{service}/{start}/{end}/"
    if quarter:
        url += quarter
    try:
        time.sleep(0.3)  # API를 호출하기 전에 0.3초 대기
        response = requests.get(url, timeout=60)
        response.raise_for_status()
        data = response.json()
    except requests.RequestException as exc:
        raise RuntimeError(f"{service} {start}~{end}행 요청 실패 ({type(exc).__name__})") from None

    page = data.get(service, data)
    result = page["RESULT"]
    if result["CODE"] == "INFO-200":
        return 0, []
    if result["CODE"] != "INFO-000":
        raise RuntimeError(f"{service}: {result['CODE']} {result['MESSAGE']}")

    total = int(page["list_total_count"])
    rows = page.get("row", [])
    if len(rows) != max(0, min(end, total) - start + 1):
        raise RuntimeError(f"{service} {start}~{end}행의 응답 건수가 예상과 다릅니다.")
    return total, rows


def collect(key, service, quarter):
    # 첫 페이지에 포함된 전체 건수를 이용해 남은 요청 범위를 정한다.
    total, rows = fetch_page(key, service, quarter, 1, PAGE_SIZE)
    for start in range(PAGE_SIZE + 1, total + 1, PAGE_SIZE):
        end = min(start + PAGE_SIZE - 1, total)
        current_total, page_rows = fetch_page(key, service, quarter, start, end)
        if current_total != total:
            raise RuntimeError(f"{service} 수집 중 전체 건수가 변경되었습니다. 다시 실행하세요.")
        rows.extend(page_rows)
    return rows


def main():
    key = getpass("서울 열린데이터광장 인증키를 입력하세요: ").strip()
    if not key:
        raise SystemExit("인증키를 입력해야 합니다.")
    DATA_DIR.mkdir(parents=True, exist_ok=True)
    for name, (service, quarter, filename) in SERVICES.items():
        rows = collect(key, service, quarter)
        if not rows:
            print(f"{name}: 조회 결과가 0건입니다.")
            continue
        path = DATA_DIR / filename
        with path.open("w", newline="", encoding="utf-8-sig") as output:
            writer = csv.DictWriter(output, fieldnames=rows[0].keys())
            writer.writeheader()
            writer.writerows(rows)
        print(f"{name}: {len(rows):,}건 저장 → {path}")


if __name__ == "__main__":
    main()
