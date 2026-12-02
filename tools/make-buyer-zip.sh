#!/usr/bin/env bash
# 구매자용 ZIP 만들기: 사용 키 입력 없이 다운로드 → 바로 실행되는 배포본.
# 사용법:  tools/make-buyer-zip.sh ["구매자 이름" ["블로그아이디"]]  → dist/네이버블로그도우미_구매자용.zip
# 지금 커밋된 코드(git HEAD)에 app/data/buyer.json 만 더해서 압축한다. 공개 저장소에는 buyer.json 이 없다.
set -euo pipefail
cd "$(dirname "$0")/.."
NAME="${1:-구매자}"
BLOG="${2:-}"
OUT="dist/네이버블로그도우미_구매자용.zip"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
mkdir -p dist "$TMP/네이버블로그도우미/app/data"
git archive HEAD | tar -x -C "$TMP/네이버블로그도우미"
rm -rf "$TMP/네이버블로그도우미/tools"
python3 - "$TMP/네이버블로그도우미/app/data/buyer.json" "$NAME" "$BLOG" <<'PY'
import json, sys, datetime
json.dump({"edition": "buyer", "name": sys.argv[2], "start": datetime.date.today().isoformat(), **({"blog": sys.argv[3]} if sys.argv[3] else {})}, open(sys.argv[1], "w", encoding="utf-8"), ensure_ascii=False, indent=2)
PY
rm -f "$OUT"
(cd "$TMP" && zip -qr "$OLDPWD/$OUT" 네이버블로그도우미)
cp "$TMP/네이버블로그도우미/app/data/buyer.json" dist/buyer.json
echo "만들었어요: $OUT (+ 이미 쓰는 사람용 dist/buyer.json)"
