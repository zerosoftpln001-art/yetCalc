# 디자이너 UI 수정 실험 환경

디자이너가 Claude Code에 채팅으로 요청해서 앱 화면(UI)을 직접 고쳐 보는 실험용 세팅입니다.
앱은 오픈소스 계산기 [yetCalc](https://github.com/Yet-Zio/yetCalc)이고, Flutter가 아니라 **네이티브 Android(Kotlin + XML 레이아웃)** 입니다.

## 전체 흐름

```
디자이너: "= 버튼을 주황색으로 바꿔줘"
   ↓
Claude: res/ 아래 XML 수정 → scripts/preview.sh로 빌드·설치·스크린샷 → 결과 보여 줌
   ↓
디자이너: 추가 요청 반복 → "끝났어, 올려줘"
   ↓
Claude: scripts/submit.sh로 design/ 브랜치에 커밋 → fork에 push → PR 생성
   ↓
개발자: PR 리뷰 후 main에 합침
```

## 세팅 구성

### 1. `CLAUDE.md`: 규칙 안내 (강제력 없음)

Claude가 세션을 시작할 때 읽는 지침입니다.

- 수정해도 되는 범위(`app/src/main/res/`)와 금지 범위(Kotlin 코드, 빌드 설정)
- 색은 `colors.xml`의 이름으로 관리하고, 레이아웃에 색 코드를 직접 쓰지 않기
- 다크 모드(`values-night/`)와 화면 크기·방향별 레이아웃(`layout-land` 등)도 함께 확인하기
- 수정 후 미리보기 찍기
- 쉬운 말로 설명하기
- 작업이 끝나면 `scripts/submit.sh`로 PR 올리기

Claude가 따르려고 하지만, 기술적으로 막는 장치는 아닙니다.

### 2. `.claude/settings.json`: 권한 차단 (실제로 막힘)

Claude Code가 아래 동작을 실행하지 못하게 거부합니다.

- `main`으로 push, 원작자 저장소(`upstream`)로 push, 강제 push
- `main` 브랜치로 전환
- `app/src/main/java/`(Kotlin 코드), `build.gradle.kts`, `gradle/`, `AndroidManifest.xml` 수정

아래 동작은 매번 묻지 않도록 허용해 두었습니다.

- `scripts/preview.sh` 실행
- `design/` 브랜치 push
- `gh pr create`(PR 생성)

다만 수정 차단은 Claude의 파일 편집 도구에만 적용되고, 셸 명령으로 고치는 것까지 막지는 못합니다.

### 3. `scripts/preview.sh`: 미리보기 도구

빌드 → 에뮬레이터에 설치 → 앱 재시작 → `previews/`에 스크린샷 저장을 한 번에 합니다.

- 이 프로젝트는 JDK 17이 필요해서, 스크립트가 JDK 17을 직접 지정합니다.
- CLAUDE.md에서 "수정 후 이 스크립트를 실행하라"고 연결해 두었습니다.
- 첫 빌드는 2~3분, 이후 작은 수정은 10초 안팎입니다. 핫 리로드는 없습니다.
- `previews/` 폴더는 git에 올라가지 않습니다(`.gitignore`).

### 3-1. `scripts/submit.sh`: PR 올리기 도구

`sh scripts/submit.sh "PR 제목" "PR 본문"` 한 줄로 커밋 → fork에 push → PR 생성을 합니다.

- `design/`으로 시작하는 브랜치가 아니면 멈춥니다.
- 저장소를 fork(`zerosoftpln001-art/yetCalc`)로 고정해 두어서, 원작자 저장소로 PR이 갈 일이 없습니다.
- 같은 브랜치에 이미 열린 PR이 있으면 새로 만들지 않고 push만 해서 그 PR을 갱신합니다.
- CLAUDE.md에서 "작업이 끝나면 이 스크립트를 실행하라"고 연결해 두었습니다.
- 자동 허용 목록에는 넣지 않았습니다. 실행할 때마다 Claude Code가 허용 여부를 묻는데, 외부로 올리기 전에 한 번 확인하는 단계로 쓸 수 있습니다.

### 4. GitHub 브랜치 보호: 최종 안전장치

실험용 fork [zerosoftpln001-art/yetCalc](https://github.com/zerosoftpln001-art/yetCalc)의 `main`에 보호 규칙을 걸어 두었습니다.

- PR 없이는 `main`에 합칠 수 없음 (관리자 계정 포함)
- 강제 push, 브랜치 삭제 금지
- 리뷰 승인은 필수 아님 (리뷰어 계정을 따로 두면 "승인 1명 필요"로 바꿀 것)

Claude Code 권한 설정은 우회될 수 있지만, 이 규칙은 GitHub 쪽에서 막기 때문에 우회되지 않습니다.

## Git 원격

| 이름 | 저장소 | 용도 |
|---|---|---|
| `origin` | zerosoftpln001-art/yetCalc | 실험용 fork. push와 PR은 여기로 |
| `upstream` | Yet-Zio/yetCalc | 원작자 저장소. push·PR 금지 |

## 디자이너 PC 준비 (저장소에 포함되지 않음)

- Android SDK와 에뮬레이터(AVD)
- JDK 17
- GitHub CLI(`gh`) 로그인: `gh auth login`
- 작업 전에 에뮬레이터 켜 두기. 꺼져 있으면 `preview.sh`가 안내 메시지를 내고 멈춥니다.

## 알려진 한계

- Claude가 권한 설정 파일(`.claude/settings.json`)을 바꾼 커밋은 Claude Code의 자동 안전 검사가 push를 막습니다. 이때는 사람이 직접 push해야 합니다.
- PR 본문에 스크린샷을 자동으로 넣을 수 없습니다. `previews/`의 이미지를 PR 댓글에 직접 끌어다 놓아야 합니다.
