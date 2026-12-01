# 디자이너 작업 규칙 (yetCalc 실험용)

이 저장소는 디자이너가 채팅으로 UI를 수정해 보는 실험용이다.
앱은 Flutter가 아니라 **네이티브 Android (Kotlin + XML 레이아웃)** 이다.

## 수정 가능한 범위
- `app/src/main/res/layout*/` — 화면 레이아웃 (XML)
- `app/src/main/res/values*/colors.xml`, `themes.xml`, `dimens.xml` — 색상, 테마, 크기
- `app/src/main/res/drawable/`, `font/`, `color/` — 아이콘, 배경, 폰트, 색 선택자
- `app/src/main/res/values*/strings.xml` — 화면 문구

## 수정 금지
- `app/src/main/java/` — Kotlin 코드(계산 로직, 화면 동작). UI 변경에 코드 수정이 꼭 필요하면 고치지 말고 "개발자 확인 필요"라고 알린다.
- `build.gradle.kts`, `gradle/`, `AndroidManifest.xml` — 빌드 설정

## 작업 방식
- 색상은 `colors.xml`의 기존 이름을 고치거나 새 이름을 추가해서 쓴다. 레이아웃에 `#RRGGBB`를 직접 쓰지 않는다.
- 색을 바꿀 때는 라이트(`values/`)와 다크(`values-night/`)를 둘 다 확인하고, 한쪽만 바꿨다면 그렇게 말한다.
- 같은 화면이 화면 크기·방향별로 여러 벌 있다 (`layout-land`, `layout-sw407dp` 등). 한 화면을 고치면 다른 벌도 같이 고칠지 묻는다.
- 수정 후에는 반드시 `sh scripts/preview.sh`로 빌드·설치하고, 출력된 스크린샷을 열어 결과를 확인한 뒤 보여준다.
- 디자이너는 개발 용어를 모를 수 있다. 무엇을 바꿨는지 쉬운 말로 설명한다.

## Git
- 원격: `origin` = 실험용 fork (zerosoftpln001-art/yetCalc), `upstream` = 원작자 저장소. `upstream`에는 절대 push하거나 PR을 열지 않는다.
- `design/` 으로 시작하는 브랜치에서만 작업한다. `main`에 직접 커밋하지 않는다.
- 새 작업을 시작하면 최신 `origin/main`에서 `design/<작업-이름>` 브랜치를 만든다: `git fetch origin && git switch -c design/<작업-이름> origin/main`

## 작업이 끝났을 때 (디자이너가 "끝났어", "올려줘"라고 하면)
1. `sh scripts/preview.sh after.png`로 최종 화면을 찍는다. 필요하면 바꾼 다른 화면도 찍는다.
2. `sh scripts/submit.sh "PR 제목" "PR 본문"`을 실행한다. 커밋, push, PR 생성을 한 번에 한다. 이미 열린 PR이 있으면 push만 해서 그 PR을 갱신한다. git/gh 명령을 따로 조합하지 않는다.
   - 제목: 무엇을 바꿨는지 한 줄 (커밋 메시지로도 쓰인다)
   - 본문: 바꾼 것을 쉬운 말로 요약 / 확인한 범위 (라이트·다크, 세로·가로 중 무엇을 봤는지) / 개발자 확인이 필요한 부분 (있다면)
3. 스크린샷은 PR 본문에 바로 올릴 수 없으니, PR 링크를 주면서 "`previews/` 폴더의 스크린샷을 PR 댓글에 끌어다 놓아 주세요"라고 안내한다.
4. PR 링크를 디자이너에게 알려 준다. 합치는 것(merge)은 개발자가 한다.
