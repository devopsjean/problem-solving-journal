# 03 - NGINX 상태 요약 (Bash)

## 문제

일반적인 형식의 NGINX 액세스 로그(access log) 파일이 주어집니다.

## 과제

다음 조건을 만족하는 Bash 스크립트를 작성하세요.

1. CLI 인자로 로그 파일 경로를 받습니다.
2. 아래 형식으로 출력합니다.
   - `TOTAL_REQUESTS=<count>`
   - `STATUS_2XX=<count>`
   - `STATUS_4XX=<count>`
   - `STATUS_5XX=<count>`
   - `TOP_IP=<ip> <count>`

## 제약 조건

- Bash와 셸 도구(`awk`, `sort`, `uniq`, `wc`)를 사용합니다.
- 빈 파일도 안전하게 처리해야 합니다.

## 예시 실행 명령

```bash
bash solutions/2026-02-23/03_nginx_status_summary.sh challenges/2026-02-23/data/nginx_access.log
```

## 학습 노트 (구현 차트)

대상 스크립트: `solutions/2026-02-23/03_nginx_status_summary.sh`

| 블록 | 하는 일 | 테스트에서 중요한 이유 |
|---|---|---|
| 해시뱅 + 엄격 모드 | `#!/usr/bin/env bash`와 `set -euo pipefail`를 사용합니다. | 조용한 실패를 막고 스크립트를 더 안전하게 동작시킵니다. |
| CLI 인자 검사 | 인자가 정확히 1개인지 검사합니다 (`$# -ne 1`). | 입력 검증 습관을 보여줍니다. |
| 파일 존재 검사 | 경로가 실제 파일인지 확인합니다 (`[[ -f "$log_file" ]]`). | 잘못된 경로에서의 비정상 동작을 방지합니다. |
| 빈 파일 가드 | 빈 로그는 0값으로 출력하고 정상 종료합니다. | “빈 파일을 우아하게 처리” 요구사항을 충족합니다. |
| 총 요청 수 계산 | `awk 'END { print NR+0 }'`로 줄 수를 계산합니다. | 포맷 노이즈 없이 빠르고 신뢰도 높은 카운트 방식입니다. |
| 2xx/4xx/5xx 카운트 | `$9`(상태 코드 필드)와 정규식을 `awk`로 사용합니다. | NGINX 공통 로그 형식에 정확히 대응합니다. |
| TOP IP 추출 | 파이프라인: `awk '{print $1}' | sort | uniq -c | sort -nr | head -n 1`. | 빈도 분석을 위한 표준 셸 패턴입니다. |
| TOP IP 예외 처리 | 결과가 없으면 `TOP_IP=- 0`을 출력합니다. | 엣지 케이스에서도 결과를 일관되게 유지합니다. |
| 최종 출력 포맷 | 요구된 키 이름/형식을 정확히 출력합니다. | 작은 포맷 오류로 자동 채점 실패하는 일을 줄입니다. |

## 필드 매핑 빠른 확인

아래와 같은 로그 한 줄이 있을 때:

```text
10.0.0.12 - - [23/Feb/2026:10:00:01 +0000] "GET /health HTTP/1.1" 200 52 "-" "curl/8.5.0"
```

| 필드 인덱스 | 의미 |
|---|---|
| `$1` | 클라이언트 IP |
| `$9` | HTTP 상태 코드 |

## 샘플 데이터 예상 출력

`challenges/2026-02-23/data/nginx_access.log` 기준 예상 결과:

```text
TOTAL_REQUESTS=10
STATUS_2XX=5
STATUS_4XX=3
STATUS_5XX=2
TOP_IP=10.0.0.12 4
```

## 라인별 해설

| 라인 | 코드 | 의미 |
|---:|---|---|
| 1 | `#!/usr/bin/env bash` | 해시뱅: 이 파일을 Bash로 실행하라는 선언입니다. |
| 3 | `set -euo pipefail` | 안전 모드: 명령 실패, 미정의 변수, 파이프 중간 실패를 오류로 처리합니다. |
| 5 | `if [[ $# -ne 1 ]]; then` | CLI 인자가 정확히 1개인지 검사합니다. |
| 6 | `echo "Usage: bash 03_nginx_status_summary.sh <access_log>" >&2` | 사용법 안내를 표준 에러(stderr)로 출력합니다. |
| 7 | `exit 1` | 잘못된 실행이므로 실패 코드로 종료합니다. |
| 8 | `fi` | 인자 검사 블록을 종료합니다. |
| 10 | `log_file="$1"` | 첫 번째 인자를 로그 파일 경로 변수로 저장합니다. |
| 12 | `if [[ ! -f "$log_file" ]]; then` | 입력 경로가 일반 파일인지 확인합니다. |
| 13 | `echo "File not found: $log_file" >&2` | 파일이 없을 때 에러 메시지를 출력합니다. |
| 14 | `exit 1` | 실패 코드로 종료합니다. |
| 15 | `fi` | 파일 존재 검사 블록을 종료합니다. |
| 22 | `if [[ ! -s "$log_file" ]]; then` | 빈 파일일 때 빠르게 처리합니다 (`-s`는 파일 크기 > 0). |
| 23 | `echo "TOTAL_REQUESTS=0"` | 빈 파일의 총 요청 수를 0으로 출력합니다. |
| 24 | `echo "STATUS_2XX=0"` | 빈 파일의 2xx 카운트를 0으로 출력합니다. |
| 25 | `echo "STATUS_4XX=0"` | 빈 파일의 4xx 카운트를 0으로 출력합니다. |
| 26 | `echo "STATUS_5XX=0"` | 빈 파일의 5xx 카운트를 0으로 출력합니다. |
| 27 | `echo "TOP_IP=- 0"` | 빈 파일의 TOP IP 기본값을 출력합니다. |
| 28 | `exit 0` | 유효한 빈 입력 처리이므로 정상 종료합니다. |
| 29 | `fi` | 빈 파일 처리 블록을 종료합니다. |
| 31 | `total_requests="$(awk 'END { print NR+0 }' "$log_file")"` | AWK의 레코드 수로 전체 요청 수를 계산합니다. |
| 33 | `status_2xx="$(` | 2xx 카운트를 위한 명령 치환을 시작합니다. |
| 34 | `awk '$9 ~ /^2[0-9][0-9]$/ { c++ } END { print c+0 }' "$log_file"` | `$9`가 2xx인 줄 수를 카운트합니다. |
| 35 | `)"` | 명령 치환을 종료합니다. |
| 36 | `status_4xx="$(` | 4xx 카운트를 위한 명령 치환을 시작합니다. |
| 37 | `awk '$9 ~ /^4[0-9][0-9]$/ { c++ } END { print c+0 }' "$log_file"` | `$9`가 4xx인 줄 수를 카운트합니다. |
| 38 | `)"` | 명령 치환을 종료합니다. |
| 39 | `status_5xx="$(` | 5xx 카운트를 위한 명령 치환을 시작합니다. |
| 40 | `awk '$9 ~ /^5[0-9][0-9]$/ { c++ } END { print c+0 }' "$log_file"` | `$9`가 5xx인 줄 수를 카운트합니다. |
| 41 | `)"` | 명령 치환을 종료합니다. |
| 43 | `top_ip_line="$(` | TOP IP 분석용 명령 치환을 시작합니다. |
| 44 | `awk '{ print $1 }' "$log_file" \| sort \| uniq -c \| sort -nr \| head -n 1` | IP를 추출하고 빈도순으로 정렬해 최다 IP 한 줄을 뽑습니다. |
| 45 | `)"` | 명령 치환을 종료합니다. |
| 47 | `if [[ -z "$top_ip_line" ]]; then` | TOP IP 결과가 비었는지 검사합니다. |
| 48 | `top_ip="-"` | 비어 있을 때 기본 IP 값을 설정합니다. |
| 49 | `top_count="0"` | 비어 있을 때 기본 카운트를 설정합니다. |
| 50 | `else` | 결과가 존재하는 정상 경로입니다. |
| 51 | `top_count="$(awk '{ print $1 }' <<< "$top_ip_line")"` | 결과 문자열의 1열(카운트)을 추출합니다. |
| 52 | `top_ip="$(awk '{ print $2 }' <<< "$top_ip_line")"` | 결과 문자열의 2열(IP)을 추출합니다. |
| 53 | `fi` | TOP IP 분기 블록을 종료합니다. |
| 55 | `echo "TOTAL_REQUESTS=$total_requests"` | 최종 총 요청 수를 출력합니다. |
| 56 | `echo "STATUS_2XX=$status_2xx"` | 최종 2xx 카운트를 출력합니다. |
| 57 | `echo "STATUS_4XX=$status_4xx"` | 최종 4xx 카운트를 출력합니다. |
| 58 | `echo "STATUS_5XX=$status_5xx"` | 최종 5xx 카운트를 출력합니다. |
| 59 | `echo "TOP_IP=$top_ip $top_count"` | 최종 TOP IP 요약을 출력합니다 (`<ip> <count>`). |
