#!/usr/bin/env bash

set -euo pipefail
# 셸 옵션과 위치 매개변수를 설정/해제합니다.
# -e: 단순 명령이 실패(종료 코드 0 초과)하면 즉시 종료합니다.
# -u: 설정되지 않은 변수를 확장하려고 하면 표준 에러를 출력하고 종료합니다.
# -o: 추가 셸 옵션을 지정합니다(여기서는 pipefail 사용).

# 가드 절: 이 스크립트는 CLI 인자 1개(로그 파일 경로)만 받습니다.
if [[ $# -ne 1 ]]; then
  # 사용법은 표준 에러로 출력해 일반 출력과 분리합니다.
  echo "Usage: bash 03_nginx_status_summary.sh <access_log>" >&2
  # 0이 아닌 종료 코드는 잘못된 실행을 의미합니다.
  exit 1
fi

log_file="$1"
# 첫 번째 명령줄 인자를 log_file 변수에 저장합니다.
# "$1"처럼 따옴표를 써서 공백/특수문자가 있어도 안전하게 처리합니다.

# 입력받은 경로가 "일반 파일"인지 검사합니다.
# ! -f 는 파일이 없거나, 디렉터리/장치 파일 등 일반 파일이 아닐 때 참입니다.
if [[ ! -f "$log_file" ]]; then
  # 잘못된 파일 경로는 표준 에러로 안내합니다.
  echo "File not found: $log_file" >&2
  # 0이 아닌 종료 코드로 비정상 종료를 알립니다.
  exit 1
fi

# 구현 내용:
# 1) 전체 요청 수 계산
# 2) 2xx, 4xx, 5xx 상태 코드 범위별 계산
# 3) TOP_IP를 "<ip> <count>" 형식으로 계산

# 로그 파일이 비어 있으면(크기 0) 추가 계산 없이 기본값을 즉시 반환합니다.
# -s 는 "파일 크기가 0보다 크다"는 의미이므로, ! -s 는 빈 파일 조건입니다.
if [[ ! -s "$log_file" ]]; then
  # 빈 파일의 경우 모든 카운트는 0, TOP_IP는 "- 0"으로 출력합니다.
  echo "TOTAL_REQUESTS=0"
  echo "STATUS_2XX=0"
  echo "STATUS_4XX=0"
  echo "STATUS_5XX=0"
  echo "TOP_IP=- 0"
  # 입력 자체는 유효하므로 성공 코드(0)로 종료합니다.
  exit 0
fi

# awk 풀이: 모든 줄을 읽은 뒤(END) NR(총 레코드 수)를 출력합니다.
# NR+0은 문자열이 아닌 숫자 형태를 강제합니다.
total_requests="$(awk 'END { print NR+0 }' "$log_file")"

# HTTP 상태 코드는 공백 기준 9번째 필드($9)에 있으므로,
# 정규식으로 2xx/4xx/5xx 범위를 각각 카운트합니다.
status_2xx="$(
  # awk 풀이: 9번째 필드($9)가 200~299 정규식과 일치하면 c를 1 증가시킵니다.
  # END에서 c+0을 출력해 매치가 없어도 0을 보장합니다.
  awk '$9 ~ /^2[0-9][0-9]$/ { c++ } END { print c+0 }' "$log_file"
)"
status_4xx="$(
  # awk 풀이: 9번째 필드($9)가 400~499와 일치하는 줄만 카운트합니다.
  awk '$9 ~ /^4[0-9][0-9]$/ { c++ } END { print c+0 }' "$log_file"
)"
status_5xx="$(
  # awk 풀이: 9번째 필드($9)가 500~599와 일치하는 줄만 카운트합니다.
  awk '$9 ~ /^5[0-9][0-9]$/ { c++ } END { print c+0 }' "$log_file"
)"

# TOP IP를 구하기 위한 선언형 할당입니다.
# 1) IP($1) 추출 -> 2) 정렬 -> 3) 빈도 집계(uniq -c) -> 4) 내림차순 -> 5) 최상위 1개
top_ip_line="$(
  # awk 풀이: 각 로그 줄에서 1번째 필드($1, client IP)만 추출합니다.
  awk '{ print $1 }' "$log_file" | sort | uniq -c | sort -nr | head -n 1
)"

# 분기 구조:
# 1) top_ip_line이 비어 있으면 안전한 기본값(-, 0)을 사용
# 2) 값이 있으면 "count ip"를 각각 분리해 변수에 저장
if [[ -z "$top_ip_line" ]]; then
  # 예외/빈 결과 처리 경로
  top_ip="-"
  top_count="0"
else
  # 정상 파싱 경로
  # awk 풀이: "count ip" 형태 문자열에서 1번째 필드(요청 수)를 추출합니다.
  top_count="$(awk '{ print $1 }' <<< "$top_ip_line")"
  # awk 풀이: 같은 문자열에서 2번째 필드(IP 주소)를 추출합니다.
  top_ip="$(awk '{ print $2 }' <<< "$top_ip_line")"
fi

# 최종 출력 단계: 문제에서 요구한 키 이름과 형식을 그대로 맞춰 출력합니다.
echo "TOTAL_REQUESTS=$total_requests"
echo "STATUS_2XX=$status_2xx"
echo "STATUS_4XX=$status_4xx"
echo "STATUS_5XX=$status_5xx"
echo "TOP_IP=$top_ip $top_count"
