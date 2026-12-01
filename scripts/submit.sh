#!/bin/sh
# 작업 마무리: 커밋 → fork에 push → PR 생성 (이미 PR이 있으면 push만 해서 PR 갱신)
# 사용법: sh scripts/submit.sh "PR 제목" "PR 본문"
set -e
cd "$(dirname "$0")/.."

REPO=zerosoftpln001-art/yetCalc
TITLE="$1"
BODY="$2"
if [ -z "$TITLE" ] || [ -z "$BODY" ]; then
  echo "사용법: sh scripts/submit.sh \"PR 제목\" \"PR 본문\"" >&2
  exit 1
fi

BRANCH=$(git branch --show-current)
case "$BRANCH" in
  design/*) ;;
  *) echo "design/ 브랜치에서만 올릴 수 있습니다. (현재: $BRANCH)" >&2; exit 1 ;;
esac

if [ -n "$(git status --porcelain)" ]; then
  git add -A
  git commit -q -m "$TITLE"
fi

git push -q -u origin "$BRANCH"

URL=$(gh pr view "$BRANCH" --repo "$REPO" --json url,state --jq 'select(.state == "OPEN") | .url' 2>/dev/null || true)
if [ -n "$URL" ]; then
  echo "기존 PR을 갱신했습니다: $URL"
else
  gh pr create --repo "$REPO" --base main --head "$BRANCH" --title "$TITLE" --body "$BODY"
fi
