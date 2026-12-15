# 💤 LazyVim 설정

[LazyVim](https://github.com/LazyVim/LazyVim)을 위한 개인 설정 파일입니다.
자세한 설치 방법은 [공식 문서](https://lazyvim.github.io/installation)를 참고하세요.

## 🚀 새 머신 설치

```bash
git clone <your-repo> ~/github/nvim
cd ~/github/nvim
make install   # macOS / Ubuntu 자동 감지 (deps → link → mason)
nvim           # 첫 실행 시 Lazy → Mason이 나머지 LSP 자동 설치
```

| 타깃 | 하는 일 |
|------|---------|
| `make install` | `deps` → `link` → `mason` |
| `make link` | `~/.config/nvim`을 저장소 절대 경로에 심볼릭 링크로 연결 |
| `make deps` | 시스템 의존성만 설치 (아래 표) |
| `make mason` | Mason 레지스트리 갱신 + kotlin-lsp 재설치 |

기존 `~/.config/nvim` 폴더·파일·링크는 `~/.config/nvim.bak`으로 이동한 뒤 연결합니다.
이미 이 저장소를 가리키거나 저장소 자체가 `~/.config/nvim`에 있으면 그대로 유지합니다.
백업이 이미 있으면 덮어쓰지 않고 중단하므로, 기존 백업을 다른 이름으로 옮긴 뒤 다시 실행하세요.
링크만 설정하려면 `make link`를 실행하세요. 저장소를 이동하거나 삭제하면 링크가 끊어집니다.

`make deps`가 설치하는 시스템 의존성:

| 도구 | 용도 | macOS | Ubuntu |
|------|------|-------|--------|
| ripgrep / fd | 검색 | brew | apt |
| Node.js | basedpyright, vtsls, prismals 등 Mason LSP | brew | nodesource |
| Java 21 + 25 (JDK) | jdtls(25+), kotlin_lsp(21) | temurin@21, temurin@25 cask | openjdk-21-jdk, openjdk-25-jdk |
| uv | Python 디버깅 (`dap-python`) | brew | astral.sh |
| Python 3 + venv | Mason의 basedpyright 설치용 가상환경 | brew (Python 미설치 시) | python3-venv |

> **Python LSP**: LazyVim의 Python extra가 Mason으로 `basedpyright`와 `ruff`를 설치합니다. 기존 PC에서는 설정 반영 후 Neovim을 재시작하고, `:Mason`에서 설치 상태를 확인하세요.

Ubuntu에서 `ensurepip is not available`로 설치가 실패하면 `make deps`로 `python3-venv`를 설치한 뒤 `:MasonInstall basedpyright`를 다시 실행하세요.

### Kotlin LSP

- `kotlin_lsp` — JetBrains **공식** 버전, 현재 사용 중
- `kotlin_language_server` — 커뮤니티 버전 (`fwcd/kotlin-language-server`), 현재 비활성화

Kotlin LSP는 프로젝트의 `org.gradle.java.home`, `.java-version`, `.sdkmanrc`, `.tool-versions`를 확인하고, 없으면 설치된 Java 21/17을 자동 선택합니다.

> **빌드 만료 주의**: `kotlin_lsp`의 실체인 JetBrains `intellij-server`는 빌드마다 만료일이 있습니다.
> 만료되면 서버가 기동 직후 `This build of intellij-server has expired`를 남기고 **exit code 7**로 죽어
> `Client kotlin_lsp quit with exit code 7`이 뜹니다. `ensure_installed`는 "설치돼 있으면 통과"라 갱신되지
> 않으므로, 이때는 `make mason`(= `:MasonUpdate` + `:MasonInstall kotlin-lsp`)으로 새 빌드를 받으세요.

---

## 🏗️ 커맨드

- **LazyExtras** : 새로운 플러그인 찾을 때 유용
  - x : 설치
  - / : 검색

## 파일·창·탭 닫기

현재 파일만 닫고 Neovim은 계속 사용하려면 `:bd` 또는 `Space b d`를 사용합니다. 명령어는 입력 후 `Enter`로 실행합니다.

| 목적 | 명령어 | 현재 설정의 단축키 |
|------|--------|--------------------|
| 현재 파일 버퍼 닫기 (Neovim 유지) | `:bd` (`:bdelete`) | `Space b d` |
| 저장하고 현재 파일 버퍼 닫기 | `:w \| bd` | — |
| 현재 분할 창 닫기 | `:close` | `Ctrl+w` → `c` |
| 현재 번호 탭 닫기 | `:tabclose` | `Space Tab d` |
| 현재 창 종료 (마지막 창이면 Neovim 종료) | `:q` | — |

`:bd`는 다른 버퍼를 보여 주며, 마지막 파일이면 빈 버퍼를 엽니다. 저장하지 않은 변경 사항이 있으면 닫기를 거부하므로, 저장하고 닫으려면 `:w | bd`를 사용합니다.

## 🎯 핵심 단축키

| 기능              | 모드 | 키맵           | 설명                                           |
| ----------------- | ---- | -------------- | ---------------------------------------------- |
| **Oil 파일 관리** | n    | `oi`           | Oil 파일 탐색기                                |
| **편집**          | v    | `gc`           | 그렙한 라인 주석                               |
|                   | v    | `*` + :%s//foo | 선택한 라인 모두 찾아서 일괄 변경              |
| **버퍼 이동**     | n    | `<S-hl>`       | 이전/다음 버퍼로 이동                          |
| **윈도우 이동**   | n    | `<C-hjkl>`     | 윈도우 이동                                    |
| **네비게이션**    | n    | `gd`           | 정의로 이동                                    |
|                   | n    | `gI`           | 구현체로 이동                                  |
|                   | n    | `<C-o>`        | 이전 포커스로 이동                             |
|                   | n    | `gr`           | 참조로 이동(cmd + b / cmd + 마우스클릭에 해당) |
|                   | n    | `gD`           | 선언으로 이동                                  |
| **LSP**           | n    | `<leader>ca`   | Code Action (Auto Import, Quick Fix 등)       |
|                   | n    | `<leader>cM`   | TS/JS 누락된 import 일괄 추가 (`Space c Shift+m`) |
|                   | n    | `<leader>cr`   | 심볼 이름 변경 (Rename)                        |
|                   | n    | `<leader>cf`   | 코드 포맷팅                                    |
|                   | n    | `K`            | Hover 문서 보기                                |
| **터미널**        | n    | `:term`        | 현재 창에서 터미널                             |
|                   | n    | `!{cmd}`       | 외부 명령어 실행                               |
|                   | t    | `<C-\><C-n>`   | 터미널 → 일반 모드                             |
| **검색**          | n    | `<leader>/`    | 저장소 문자열 검색 (특수문자 literal 검색)     |
|                   | pick | `<A-r>`        | literal/regex 검색 모드 전환                    |
| **검색/치환**     | n    | `<leader>sr`   | grug-far 열기 (여러 줄 붙여넣기 검색/치환)     |
|                   | v    | `<leader>sr`   | 선택 영역 안에서만 검색/치환 (GrugFarWithin)   |
| **디버깅**        | n    | `<leader>db`   | 브레이크포인트 토글                            |
|                   | n    | `<leader>dc`   | 디버깅 시작/계속                               |
|                   | n    | `<leader>do`   | 스텝 오버                                      |
|                   | n    | `<leader>di`   | 스텝 인                                        |
|                   | n    | `<leader>dO`   | 스텝 아웃                                      |
|                   | n    | `<leader>dq`   | 디버깅 종료                                    |
|                   | n    | `<leader>du`   | 디버그 UI 토글                                 |
| **Diffview**      | n    | `<leader>gd`   | 현재 파일을 HEAD와 비교                        |
|                   | n    | `<leader>gD`   | 저장소 전체 Git Diff                           |
|                   | n    | `<leader>gH`   | 현재 파일 Git 커밋 히스토리                    |
|                   | n    | `<leader>gA`   | 저장소 전체 Git 커밋 히스토리                  |
|                   | diff | `]c` / `[c`    | 다음/이전 변경 hunk 이동                       |
|                   | diff | `<Tab>` / `<S-Tab>` | 다음/이전 파일 이동                       |
|                   | diff | `<leader>b`    | 파일 패널 표시/숨김                            |
|                   | diff | `<leader>e`    | 파일 패널로 포커스 이동                        |
|                   | diff | `g<C-x>`       | Diff 레이아웃 순환                             |
|                   | diff | `g?`           | 현재 화면의 Diffview 키맵 도움말               |
| **Claude Code**   | n    | `<leader>ac`   | Claude Code 토글                               |
|                   | n    | `<leader>af`   | Claude Code 포커스                             |
|                   | n    | `<leader>ar`   | Claude Code 재개 (Resume)                      |
|                   | n    | `<leader>aC`   | Claude Code 계속 (Continue)                    |
|                   | n    | `<leader>am`   | Claude 모델 선택                               |
|                   | n    | `<leader>ab`   | 현재 버퍼 추가                                 |
|                   | v    | `<leader>as`   | 선택 영역 Claude에 전송                        |
|                   | n    | `<leader>aa`   | Diff 승인                                      |
|                   | n    | `<leader>ad`   | Diff 거부                                      |

## 🔍 Diffview 사용 가이드

**사용 플러그인**: [dlyongemallo/diffview-plus.nvim](https://github.com/dlyongemallo/diffview-plus.nvim) (`sindrets/diffview.nvim`의 활발히 유지보수되는 포크)

- **의존성**: nvim-lua/plenary.nvim
- **요구사항**: Git 2.31 이상
- **설정 파일**: `lua/plugins/diffview.lua`

변경 파일을 하나의 탭에서 순회하고 Git merge/rebase 충돌을 3-way 화면으로 해결하는 플러그인입니다. 일반 diff와 파일 이력은 Unified 화면(`diff1_inline`)을 쓰고, 충돌 화면은 OURS/THEIRS 위에 편집 결과를 넓게 배치하는 `diff3_mixed` 레이아웃을 씁니다. 2026-08-02에 LazyVim/snacks.nvim 기본 `<leader>gd`/`gD`/`gi`(git diff picker)를 대체하며 도입했습니다.

### 시나리오별 사용법

**1) 현재 파일만 빠르게 검토**

```
<leader>gd
```

`DiffviewOpen HEAD -- %`와 동일합니다. 지금 열려 있는 버퍼를 HEAD와 비교하는 Unified diff 화면을 엽니다. 파일 하나만 볼 때 저장소 전체 diff보다 빠릅니다.

**2) 저장소 전체 리뷰 (staged + unstaged + conflict)**

```
<leader>gD
```

`DiffviewOpen`과 동일합니다. 왼쪽 파일 패널에 변경된 모든 파일이 나열되고, 각 파일을 선택하면 오른쪽에 diff가 뜹니다. `git status`에 걸리는 파일(스테이지 여부 무관, 병합 충돌 포함)이 전부 대상입니다.

**3) 특정 커밋/브랜치 범위 비교**

키맵이 없는 명령형 사용법으로, Command-line에서 `git-rev` 인자를 직접 넘깁니다.

| 명령 | 설명 |
|------|------|
| `:DiffviewOpen HEAD~2` | HEAD~2 커밋과 워킹 디렉토리 비교 |
| `:DiffviewOpen HEAD~2..HEAD` | 두 커밋 사이 변경분만 비교 |
| `:DiffviewOpen main...feature` | 두 브랜치 사이 변경분 비교 (merge-base 기준) |
| `:DiffviewOpen HEAD -- lua/plugins` | 특정 경로로 범위 한정 |

리뷰가 끝나면 그냥 `:DiffviewClose` (또는 `q`)로 닫으면 됩니다.

**4) 파일 히스토리(커밋 로그) 탐색**

```
<leader>gH
```

`DiffviewFileHistory %`와 동일하게 현재 파일의 커밋 이력을 좌측 로그 패널 + 우측 diff로 보여줍니다. 로그 패널에서 커밋을 선택하면 그 커밋이 해당 파일에 남긴 변경분이 오른쪽에 표시됩니다.

저장소 전체 커밋 이력은 `<leader>gA`로 엽니다. `DiffviewFileHistory`와 동일하며, 현재 버퍼 경로를 넘기지 않아 Oil 탐색기에서도 사용할 수 있습니다. `<leader>gH`는 Oil에서 파일을 연 뒤 사용합니다.

- `<leader>gA` 또는 `:DiffviewFileHistory` — 파일 지정 없이 저장소 전체 히스토리
- `:DiffviewFileHistory %` — 현재 버퍼만
- `:DiffviewFileHistory lua/` — 디렉토리 단위 (해당 디렉토리에 영향을 준 커밋만)
- `:DiffviewFileHistory --range=v1.0.0..HEAD` — 특정 범위로 로그 제한
- 비주얼 모드에서 라인을 선택하고 `:'<,'>DiffviewFileHistory` — 선택한 줄에 영향을 준 커밋만 필터링

### 파일 패널 / 로그 패널 키맵

| 키맵 | 설명 |
|------|------|
| `<Tab>` / `<S-Tab>` | 다음/이전 파일로 이동 |
| `<C-h>` / `<C-l>` | 왼쪽/오른쪽 창으로 이동 (파일 패널 ↔ INDEX ↔ WORKING TREE) |
| `]c` / `[c` | 다음/이전 변경 hunk로 이동 (diff 창 안에서) |
| `<leader>b` | 파일 패널 표시/숨김 토글 |
| `<leader>e` | 파일 패널로 포커스 이동 |
| `-` | 파일 패널에서 선택 파일 Stage/Unstage |
| `S` | 모든 파일 Stage |
| `U` | 모든 Stage 해제 |
| `X` | 선택 파일 변경 사항 되돌리기 (Restore entry, 실행 전 확인) |
| `do` | 커서 위치의 hunk를 왼쪽 버전으로 되돌리기 (diff 창, 저장은 `:w`) |
| `R` | 파일 패널 새로고침 |
| `gf` | 원래 탭에서 현재 파일 열기 |
| `gF` | 현재 파일을 일반 편집 탭에서 열면서 Diffview 닫기 |
| `g<C-x>` | 사용 가능한 diff 레이아웃 순환 |
| `g?` | 현재 화면(파일 패널/로그/diff)의 키맵 도움말 |
| `q` | Diffview 닫기 |

### 인라인 화면에서 코드 접기와 펼치기

일반 diff와 파일 히스토리의 Unified 화면(`diff1_inline`)을 열면 변경된 줄과 앞뒤 문맥은 그대로 보이고, 변경 없이 길게 이어지는 구간은 자동으로 접힙니다. `lua/plugins/diffview.lua`에서 `view.inline.fold_unchanged = true`로 설정했습니다.

Diffview 코드 창과 일반 편집 창에서 **노멀 모드**로 아래 키를 눌러 접힌 구간을 조작할 수 있습니다.

| 키 | 동작 |
|----|------|
| `za` | 커서가 있는 구간을 펼치거나 다시 접기 |
| `zo` | 커서가 있는 구간 펼치기 |
| `zc` | 커서가 있는 구간 접기 |
| `zR` | 현재 창의 모든 구간 펼치기 |
| `zM` | 현재 창의 모든 구간 접기 |

### 선택한 줄만 Stage

`Space g D` (`:DiffviewOpen`)로 열고 **Changes**의 파일을 선택합니다. 기본 화면인 Unified에서 `g<C-x>`를 한 번 눌러 좌우 비교로 전환합니다. 줄 단위 stage는 좌우·상하 비교에서 지원하며, Unified에서는 지원하지 않습니다.

1. `Ctrl+h` / `Ctrl+l`로 코드 창에 포커스를 옮깁니다.
2. 오른쪽 **WORKING TREE**에서 `V`로 줄을 선택하고, 여러 줄이면 `j` / `k`로 범위를 늘립니다.
3. `s`를 누르면 선택한 줄만 stage되고 파일 목록이 갱신됩니다.

삭제된 줄은 왼쪽 **INDEX** 창에서 선택한 뒤 `s`를 누릅니다. 실제 파일 내용은 유지하고 Git index에 선택한 변경만 반영합니다.

Visual 모드의 `s`는 일반 편집 창에서는 Flash 점프지만, Diffview 코드 창에서는 선택 줄 stage로 덮어씁니다. 파일 패널의 NORMAL 모드에서 누르는 `s`는 파일 전체를 Stage/Unstage합니다.

### 변경 사항 되돌리기 (Discard)

Discard는 오른쪽 작업 파일을 왼쪽 버전으로 되돌리는 동작입니다. 왼쪽 버전은 Diffview를 연 방법에 따라 다릅니다.

| 여는 방법 | 왼쪽 버전 | 되돌린 결과 |
|-----------|-----------|-------------|
| `<leader>gD` (`:DiffviewOpen`)의 Changes | INDEX | stage하지 않은 변경만 사라지고, stage한 변경은 남음 |
| `<leader>gd` (`:DiffviewOpen HEAD -- %`) | HEAD | stage한 변경까지 사라짐 |

**파일 단위: `X`**

파일 패널에서 파일에 커서를 두고 `X`를 누릅니다. `w`로 여러 파일을 선택한 뒤 누르면 선택한 파일을 한 번에 되돌립니다. 디렉토리에서 누르면 그 안의 파일 전체가 대상입니다.

원래 diffview의 `X`는 확인 없이 바로 실행됩니다. 이 설정은 `X`를 덮어써서 `"<대상>의 변경 사항을 되돌릴까요?"`를 먼저 묻습니다. `y`를 누르면 실행하고, `n`이나 `<Esc>`를 누르면 취소합니다. 파일 히스토리 패널의 `X`(커서 위치 커밋의 파일 상태로 되돌리기)도 똑같이 확인을 받습니다.

되돌리면 `File restored from index. Undo with ...` 메시지가 나옵니다. 되돌리기 전 내용은 git에 백업되므로, 실수했으면 메시지의 Undo 명령으로 복구합니다. 메시지를 놓쳤으면 `:messages`나 `:DiffviewLog`에서 다시 봅니다. 추적되지 않는(untracked) 파일에 `X`를 쓰면 파일이 디스크에서 삭제됩니다.

**hunk 단위: `do`**

diff 창에서 `d`와 `o`를 이어서 누릅니다. `do`는 Vim 내장 diff 명령 "diff obtain"(`:diffget`)이며, 커서 위치의 hunk를 왼쪽 버전으로 가져옵니다.

| 레이아웃 | 사용법 | 되돌리는 범위 |
|----------|--------|---------------|
| `diff1_inline` (기본 Unified) | `do` | 커서 위치의 hunk 전체 |
| `diff1_inline` | `V`로 줄 선택 후 `do` | 선택 범위에 걸친 hunk 전체 (선택하지 않은 줄도 hunk에 속하면 함께 되돌아감) |
| `diff2_horizontal` / `diff2_vertical` | 오른쪽 창에서 `do` | 커서 위치의 hunk 전체 |
| `diff2_horizontal` / `diff2_vertical` | 오른쪽 창에서 `V`로 줄 선택 후 `:'<,'>diffget` | 선택한 줄만 |

`do`는 버퍼만 바꾸고 저장하지 않으므로, 끝나면 `:w`로 저장해야 파일에 반영됩니다. Unified 화면의 `do`는 플러그인 키맵이라 `d`를 누른 뒤 `o`를 바로 이어 눌러야 합니다. 늦게 누르면 `d`가 일반 삭제로 처리됩니다. 좌우 비교의 `do`는 Vim 내장 명령이라 시간 제한이 없습니다.

몇 줄만 골라 되돌리려면 `g<C-x>`로 좌우 비교로 바꾼 뒤 `:'<,'>diffget`을 씁니다. Diffview 밖의 일반 편집 창에서는 gitsigns의 `<leader>ghr`을 visual 모드로 쓰면 선택한 줄만 INDEX 기준으로 되돌립니다. 이 방법도 저장은 `:w`로 따로 해야 합니다.

### Merge/Rebase 충돌 해결 (3-way)

충돌이 있는 저장소에서 `<leader>gD`(`:DiffviewOpen`)를 실행하면 conflict 상태인 파일이 파일 패널에 표시되고, 선택 시 `diff3_mixed` 레이아웃(위에 OURS / THEIRS, 아래에 편집 결과 창)이 열립니다.

| 키맵 | 설명 |
|------|------|
| `<leader>co` | OURS 버전 선택 |
| `<leader>ct` | THEIRS 버전 선택 |
| `<leader>cb` | BASE 버전 선택 |
| `<leader>ca` | 세 버전 모두 선택(순서대로 삽입) |
| `dx` | 현재 conflict 영역 삭제 |
| `]x` / `[x` | 다음/이전 충돌 지점으로 이동 |

대문자 버전(`<leader>cO`, `<leader>cT`, `<leader>cB`, `<leader>cA`, `dX`)은 커서 위치의 충돌 하나가 아니라 **파일 전체의 모든 충돌**에 같은 선택을 적용합니다. 해결이 끝난 파일은 파일 패널에서 `-`로 stage하고, 전부 끝나면 평소처럼 `git commit`으로 마무리합니다.

### 레이아웃 종류

`g<C-x>`로 순환하거나 `opts.view`에서 기본값을 지정합니다 (현재 설정은 아래 세 상황을 구분해 지정되어 있음, `lua/plugins/diffview.lua` 참고).

| 레이아웃 | 적용 대상 (현재 설정) | 설명 |
|----------|----------------------|------|
| `diff2_horizontal` | `g<C-x>` 순환 시 선택 가능 | 좌우 2-way 비교 |
| `diff3_mixed` | Merge conflict | OURS/THEIRS 위 + 편집 결과 아래로 넓게 배치, `disable_diagnostics = true`로 LSP 진단 숨김 |
| `diff2_vertical` | `g<C-x>` 순환 시 선택 가능 | 상하 2-way 비교 |
| `diff1_inline` | 일반 diff, 파일 히스토리 (기본값) | 단일 창에 word-diff 인라인 표시 (unified diff) |

`g<C-x>`는 기본 레이아웃(`diff1_inline`)에서 시작해 `diff2_horizontal` → `diff2_vertical` 순서로 순환합니다. `enhanced_diff_hl = true` 옵션으로 word-diff 하이라이트가 더 세밀하게 표시되도록 설정되어 있습니다.

`lua/plugins/diffview.lua`의 `opts.view.default.layout`과 `opts.view.file_history.layout`은 모두 `"diff1_inline"`으로 설정되어 있습니다. 기본값을 좌우 비교로 바꾸려면 두 값을 `"diff2_horizontal"`로 변경합니다.

### 명령어 요약

| 명령 | 설명 |
|------|------|
| `:DiffviewOpen [git-rev] [-- path ...]` | Diffview 열기 |
| `:DiffviewClose` | 현재 Diffview 닫기 |
| `:DiffviewToggleFiles` | 파일 패널 토글 |
| `:DiffviewFocusFiles` | 파일 패널로 포커스 이동 |
| `:DiffviewRefresh` | git 상태 다시 읽어서 새로고침 (외부에서 커밋/스테이지 변경 시) |
| `:DiffviewFileHistory [paths] [flags]` | 파일/디렉토리/저장소 커밋 이력 열기 |

## 🧭 Config

### Claude Code

**사용 플러그인**: [coder/claudecode.nvim](https://github.com/coder/claudecode.nvim)

- **의존성**: folke/snacks.nvim
- **요구사항**: Claude Code CLI 설치 필요

**설정 확인**:

```vim
# Claude Code 연결 상태 확인
:ClaudeCodeStatus

# 디버그 로깅 활성화 (필요시)
# lua/plugins/claude-code.lua 파일에 추가:
opts = {
  log_level = "debug",
}
```

**사용 팁**:

1. `<leader>ab`로 현재 버퍼를 Claude에 추가
2. Visual 모드에서 코드 선택 후 `<leader>as`로 전송
3. Oil이나 NvimTree에서 `<leader>as`로 파일 추가
4. Diff 제안이 나타나면 `<leader>aa`로 승인 또는 `<leader>ad`로 거부

### grug-far.nvim (여러 줄/특수문자 검색 및 치환)

**사용 플러그인**: [MagicDuck/grug-far.nvim](https://github.com/MagicDuck/grug-far.nvim)

Snacks/fzf 계열 피커의 검색창은 항상 버퍼 1번째 줄만 검색어로 읽기 때문에, 여러 줄 코드를 붙여넣으면 첫 줄 이후가 조용히 버려집니다. grug-far는 검색/치환 입력이 일반 멀티라인 버퍼라 이 문제가 애초에 없고, 기본으로 여러 줄 검색·치환(Multiline search & replace)을 지원합니다. 내부적으로 `rg`(기본) 또는 `ast-grep` 엔진을 그대로 사용하고, 결과가 잘못되면 `rg`/`ast-grep`의 실제 에러 메시지를 그대로 보여줍니다.

**사용법**:

1. `<leader>sr`로 grug-far 버퍼 열기 (`GrugFar`)
2. 비주얼 모드에서 `<leader>sr`을 누르면 선택 영역으로만 범위를 좁혀서 검색/치환 (`GrugFarWithin`)
3. `Search:` 입력에 검색어(여러 줄 붙여넣기 가능)를 채우면 디바운스로 자동 검색
4. `Replace:` 입력을 채우면 diff가 표시되고, `<localleader>r`(Replace)로 실제 치환 실행
5. `Esc`로 일반 모드로 전환한 뒤 `j` / `k`로 원하는 결과 줄에 커서를 놓고 `Enter`(Goto)를 누르면 해당 파일의 위치로 이동. `<localleader>o`(Open)는 검색창에 커서를 유지한 채 열기
6. `<localleader>c`로 grug-far 버퍼 닫기

> `<localleader>`를 별도로 설정하지 않았다면 기본값은 `\`입니다 (예: `<localleader>r` = `\r`).

**자주 쓰는 키맵** (buftype이 grug-far인 버퍼 안에서, normal 모드):

| 키맵 | 설명 |
|------|------|
| `Enter` | 커서가 놓인 검색 결과의 파일·위치로 이동 |
| `<localleader>o` | 검색창에 커서를 유지한 채 결과 파일 열기 |
| `<localleader>r` | Replace 실행 |
| `<localleader>s` | 결과 영역 편집 내용을 원본 파일에 동기화 (Sync Locations) |
| `<localleader>e` | 검색 엔진 전환 (ripgrep / astgrep / astgrep-rules) |
| `<localleader>w` | 실행되는 전체 CLI 커맨드 표시 토글 |
| `<localleader>t` | 검색 히스토리 열기 |
| `<localleader>q` | 결과를 quickfix 리스트로 열기 |
| `<localleader>c` | grug-far 버퍼 닫기 |
| `g?` | grug-far 키맵 도움말 |

**기본 검색 모드**: `Flags:`의 기본값은 `--multiline --fixed-strings`입니다. `{`, `(`, `.` 등을 정규식으로 해석하지 않고 코드 그대로 검색하며, 여러 줄 코드도 붙여넣을 수 있습니다. 공백·들여쓰기·개행도 일치해야 합니다. 정규식이 필요하면 `Flags:`에서 `--fixed-strings`를 지우세요.

설정 변경 후에는 Neovim을 재시작하세요. 이미 열린 검색창에는 `Flags:`에 `--fixed-strings`를 추가하면 바로 적용됩니다. `--multiline` 사용 시 Sync/quickfix 액션은 비활성화되므로 치환에는 `Replace` 액션을 사용하세요.

**설정 파일**: `lua/plugins/grug-far.lua`

### baleia.nvim (ANSI 색상 보기)

**사용 플러그인**: [m00qek/baleia.nvim](https://github.com/m00qek/baleia.nvim)

로그 파일에 섞인 ANSI 이스케이프 시퀀스(`\e[31m` 같은 색 코드)를 버퍼 안에서 실제 색으로 보여 줍니다. 8/16/256/TrueColor를 지원합니다.

| 상황 | 사용법 |
|------|--------|
| 자동 적용 | `*.log`, `*.ansi` 파일을 열면(다시 읽을 때도) 색이 입혀집니다. |
| 수동 적용 | 다른 확장자는 `:BaleiaColorize`로 현재 버퍼에 색을 입힙니다. |

> **저장 주의**: 색을 입히면 버퍼에서 ANSI 코드가 제거됩니다. 열어 둔 상태에서 `:w`로 저장하면 코드가 없는 내용이 파일에 써지므로 읽기 전용으로 보는 용도로만 쓰세요. 닫을 때 저장 확인이 뜨지 않도록 수정 표시는 자동으로 지웁니다.

**한계**: 파일을 열 때 이미 있는 내용만 색칠합니다. `tail -f`처럼 줄이 계속 추가되는 버퍼를 따라가며 색칠하지는 않습니다.

**설정 파일**: `lua/plugins/baleia.lua`

### Kotlin·Python·Java import 선택

붙여넣은 코드에서도 이름을 다시 입력하지 않고 import할 모듈을 고를 수 있습니다.

1. import가 필요한 이름 위에서 `<leader>ca`를 누릅니다.
2. `Choose import for 이름`을 선택합니다.
3. Python은 모듈 경로, Kotlin·Java는 패키지 경로를 확인하고 원하는 후보를 선택합니다.

취소하면 코드를 유지합니다. 선택 중 코드를 수정하면 오래된 import 편집을 적용하지 않습니다.
후보는 언어 서버가 인식한 프로젝트와 의존성 범위에서 표시됩니다. Java의 `Organize imports`는 기존 jdtls 기능을 사용합니다.

### Python

**사용 서버**: Basedpyright + Ruff (LazyVim `lang.python` extra)

- **설치**: Mason이 `basedpyright`와 `ruff`를 자동 설치합니다. 프로젝트에 LSP 패키지를 추가할 필요는 없습니다.
- **Basedpyright**: 자동완성, 자동 import, 정의·참조·구현체 탐색, 타입 검사
- **Ruff**: lint, import 정리, 포맷팅
- 기존 `pylsp`·`pylsp-mypy`·Rope 설정은 제거했습니다. 타입 검사 결과는 mypy와 다를 수 있습니다.

**사용법**:

1. `gd` 또는 `F2`로 정의 위치로 이동
2. 추상 클래스·메서드에서 `gI`로 구현체 탐색
3. `gr`로 참조 탐색, `<leader>ca`로 import 추가·정리 등 Code Action 실행

**서버 선택** (`lua/config/options.lua`):

```lua
vim.g.lazyvim_python_lsp = "basedpyright"
```

자동 import 후보를 활성화하며, Ruff의 hover 충돌 방지는 LazyVim Python extra의 기본값을 사용합니다.
Basedpyright는 기본 타입 검사 모드가 `recommended`이며, 프로젝트의 `pyrightconfig.json` 또는 `pyproject.toml`에서 조정할 수 있습니다.
구현체 탐색에는 Basedpyright 1.34.0 이상이 필요합니다. `:checkhealth vim.lsp`에서 `basedpyright`와 `ruff` 연결을 확인하세요.

참고: [LazyVim Python](https://www.lazyvim.org/extras/lang/python), [Basedpyright 구현체 탐색](https://docs.basedpyright.com/latest/benefits-over-pyright/pylance-features/#go-to-implementations)

### TypeScript/JavaScript

**사용 서버**: vtsls (TypeScript Language Server)

- **기본 설정**: LazyVim extras (`lang.typescript`) 자동 설치
- **주요 기능**:
  - **Auto Import**: 자동 import 제안 및 추가
  - **Organize Imports**: import 문 자동 정리
  - **Quick Fix**: 타입 에러 자동 수정 제안
  - **Code Actions**: 리팩토링 및 코드 개선 제안

**Auto Import 사용법**:

1. **Code Action 방식**:
   - 정의되지 않은 심볼에 커서 위치
   - `<leader>ca` 키로 Code Action 메뉴 열기
   - "Add import from ..."을 선택하면 import 대상과 경로를 고르는 목록 열기
   - 같은 이름의 다른 모듈, 상대 경로, `tsconfig.json`의 `baseUrl`·`paths` 경로 중 선택
   - 붙여넣은 이름을 다시 입력할 필요 없이 선택한 import만 추가. 취소하면 코드 유지
   - 경로 후보는 TypeScript가 해석하는 경로 기준이며, Jest 등의 별칭 설정은 별도로 필요

2. **자동 완성 방식**:
   - 코드 작성 중 자동완성 메뉴에서 심볼 선택
   - vtsls가 자동으로 import 문 추가

3. **Import 정리**:
   - `<leader>ca` 후 "Organize Imports" 선택
   - 사용하지 않는 import 제거 및 정렬

**추가 기능**:
- `<leader>co`: Source Action (Organize Imports, Remove Unused 등)
- `<leader>cR`: 파일 이름 변경 및 import 경로 자동 업데이트

**Prisma 생성 타입 탐색**:

- `node_modules/.prisma/client/index.d.ts`가 1.5MB를 넘으면 `bigfile`로 열려 Treesitter 강조가 꺼집니다. 이 파일에는 예외로 vtsls를 연결하므로 안에서도 `gd`로 타입 정의를 따라갈 수 있습니다.
- 타입 정의로 갈 때는 `gd`를 씁니다. `gI`는 구현체를 찾는 키라서 구현체가 없는 타입에서는 결과가 나오지 않습니다.
- TypeScript 소스를 먼저 열어 vtsls가 실행된 상태여야 합니다. 생성 파일만 바로 열면 연결되지 않습니다.

### Java

**사용 플러그인**: [nvim-jdtls](https://github.com/mfussenegger/nvim-jdtls) (LazyVim `lang.java` extra)

- **기본 설정**: LazyVim `lang.java` extra가 jdtls를 실행합니다. `lua/plugins/java.lua`의 nvim-java는 비활성화되어 있습니다.
- **요구사항**: jdtls 실행에 Java 25 이상 필요 (1.63.0부터, 21로 실행하면 exit code 13으로 종료)
- **JDK 선택** (`lua/plugins/jdtls.lua`): `JAVA_HOME`이 25 미만이면 설치된 JDK 중 25 이상에서 가장 낮은 버전으로 jdtls를 실행하고, 설치된 JDK를 모두 `java.configuration.runtimes`에 등록합니다.

**주요 기능**:

- LSP (언어 서버): 자동 완성, 오류 검사, 리팩토링

**설치 후 확인**:

```bash
# Mason 설치 확인
:MasonLog
# Java 프로젝트에서 LSP 상태 확인
:LspInfo
```

**Lombok 문제 해결**:

```bash
# lombok.jar 다운로드 및 설치 (필요시)
curl -L https://projectlombok.org/downloads/lombok.jar -o /tmp/lombok.jar
cp /tmp/lombok.jar ~/.local/share/nvim/mason/packages/jdtls/lombok.jar
```

## 🔧 트러블슈팅

### Java/Lombok 에러

**에러**: `Error opening zip file or JAR manifest missing : lombok.jar`

**원인**:

- lombok.jar 파일 경로 오류
- 파일 손상 또는 불완전한 다운로드
- JDTLS와 Lombok 버전 호환성 문제

**해결 방법**:

1. **Lombok JAR 파일 재설치**:

```bash
# 기존 파일 삭제
rm ~/.local/share/nvim/mason/packages/jdtls/lombok.jar

# 최신 버전 다운로드
curl -L https://projectlombok.org/downloads/lombok.jar -o /tmp/lombok.jar

# Mason jdtls 디렉토리에 복사
cp /tmp/lombok.jar ~/.local/share/nvim/mason/packages/jdtls/lombok.jar

# 파일 권한 확인
chmod 644 ~/.local/share/nvim/mason/packages/jdtls/lombok.jar
```

2. **JAR 파일 무결성 확인**:

```bash
# JAR 파일이 유효한지 확인
jar tf ~/.local/share/nvim/mason/packages/jdtls/lombok.jar | head
```

3. **Neovim 완전 재시작**:

- Neovim을 완전히 종료하고 다시 시작
- `:LspRestart` 명령어로 LSP 서버 재시작

4. **Mason 재설치** (극단적인 경우):

```bash
# Mason 캐시 초기화
rm -rf ~/.local/share/nvim/mason
```

### Copilot.lua 에러

**에러**: `BugIndicatingError: Assertion Failed: unexpected state`

**원인**:

- Copilot.lua 플러그인 내부 상태 동기화 문제
- LSP 클라이언트와 Copilot 서비스 간 통신 오류
- 플러그인 버전 호환성 문제

**해결 방법**:

1. **플러그인 업데이트**:

```vim
:Lazy sync
```

2. **Copilot 재인증**:

```vim
:Copilot auth
```

3. **LSP 클라이언트 상태 확인**:

```vim
:lua print(vim.inspect(require("copilot.client").status()))
```

4. **Copilot 서비스 재시작**:

```vim
:Copilot disable
:Copilot enable
```

5. **디버그 로깅 활성화** (설정 파일에 추가):

```lua
require("copilot").setup({
  panel = { enabled = true },
  suggestion = { enabled = true },
  copilot_node_command = "node",
  server_opts_overrides = {
    trace = "verbose",
    settings = {
      advanced = {
        listCount = 10,
        inlineSuggestCount = 3,
      }
    }
  }
})
```

6. **완전한 초기화** (극단적인 경우):

```bash
# Copilot 관련 캐시 및 설정 삭제
rm -rf ~/.config/github-copilot
rm -rf ~/.local/share/nvim/copilot
```

### 일반적인 해결 방법

1. **Neovim 버전 확인 및 업데이트**:

```bash
nvim --version
# 최신 버전으로 업데이트 권장 (0.10+ 필요)
```

2. **플러그인 의존성 확인**:

```vim
:checkhealth
```

3. **로그 파일 확인**:

```vim
:messages
:LspLog
```

## 📚 핵심 개념

### CMP (Completion Engine)

**자동완성 엔진**으로, 사용자가 코드를 작성할 때 실시간으로 완성 제안을 제공합니다.

- **역할**: LSP, 버퍼, 경로 등 다양한 소스의 완성 제안을 통합하여 UI로 표시
- **현재 사용**: **blink.cmp** (LazyVim 2025년 기본값)
- **주요 소스**:
  - `lsp`: LSP 서버의 자동완성
  - `buffer`: 현재 버퍼의 텍스트
  - `path`: 파일 경로
  - `snippets`: 코드 스니펫

### LSP (Language Server Protocol)

**언어 서버 프로토콜**은 에디터와 언어 서버 간의 표준 프로토콜입니다.

- **주요 기능**:
  - 자동완성 (Autocompletion)
  - 정의로 이동 (Go to Definition)
  - 참조 찾기 (Find References)
  - 진단 (Diagnostics - 오류/경고)
  - 코드 액션 (Code Actions)
  - 리팩토링 (Refactoring)

## 🔍 현재 설정 분석

### Completion Engine

**blink.cmp**를 사용 중이며, 다음과 같이 설정되어 있습니다 (`lua/plugins/copilot.lua`):

```lua
sources = { "lsp", "path", "snippets", "buffer" }
```

- ✅ **중복 없음**: nvim-cmp는 사용하지 않음
- ✅ **Copilot 분리**: Copilot은 blink.cmp 소스가 아니라 ghost text(회색 인라인 제안)로 표시
  - 같은 제안이 메뉴와 ghost text에 중복으로 뜨지 않도록 blink.cmp 소스에서 뺐습니다
  - `<Tab>`은 Copilot 제안 적용 전용이고, blink.cmp 메뉴는 `↑`/`↓`로 고르고 `Enter`로 적용

### LSP 서버 상세

현재 활성화된 LSP 서버와 설정:

| 언어 | LSP 서버 | 추가 도구 | 특징 |
|------|---------|----------|------|
| **Python** | basedpyright | ruff (linting, import 정리) | LazyVim Python extra, Mason 설치 |
| **Java** | jdtls | - | LazyVim `lang.java` extra(nvim-jdtls), `lua/plugins/jdtls.lua` |
| **TypeScript/JS** | vtsls | eslint (`linting.eslint` extra) | LazyVim extras, `lua/plugins/typescript.lua` |
| **JSON** | jsonls | schemastore | LazyVim extras |
| **YAML** | yamlls | - | LazyVim extras |
| **Docker** | dockerls | - | LazyVim extras |
| **Kotlin** | kotlin_lsp | - | kotlin.nvim이 실행, `lua/plugins/kotlin.lua` |
| **TOML** | taplo | - | LazyVim extras |
| **PHP** | intelephense | - | `lua/plugins/php.lua` |
| **Prisma** | prismals | - | `lua/plugins/nvim-lspconfig.lua` |
| **Dart** | dartls | - | FVM으로 실행, `lua/plugins/nvim-lspconfig.lua` |

## 📊 2025 트렌드 비교

### blink.cmp vs nvim-cmp

**현재 사용**: blink.cmp ✅

| 비교 항목 | blink.cmp (사용 중) | nvim-cmp (레거시) |
|----------|---------------------|-------------------|
| **성능** | 0.5-4ms (키 입력당) | 60ms debounce + 2-50ms hitches |
| **Fuzzy Matcher** | Rust 기반 frizbee (fzf 대비 6배 빠름) | fzf 스타일 |
| **기본 소스** | LSP, buffer, path, snippets 내장 | 모두 외부 플러그인 필요 |
| **Fuzzy Matching** | Typo-resistant (오타 허용) | 표준 fuzzy |
| **Scoring** | Frecency + Proximity | Proximity + 선택적 Recency |
| **트렌드** | 2025년 LazyVim 기본값 | 호환성 유지 (Neovim 0.9) |

**참고 자료**:
- [blink.cmp GitHub](https://github.com/Saghen/blink.cmp)
- [LazyVim Discussion: How to replace blink.cmp with nvim-cmp?](https://github.com/LazyVim/LazyVim/discussions/6388)
- [kickstart.nvim Issue: Use blink.cmp over nvim-cmp?](https://github.com/nvim-lua/kickstart.nvim/issues/1331)

### Python LSP 선택

**현재 사용**: Basedpyright + Ruff

| 비교 항목 | Pyright | Basedpyright (사용 중) | pylsp |
|----------|---------|-----------------------|-------|
| 유지보수 | Microsoft | Pyright 기반 커뮤니티 포크 | Spyder IDE 팀·커뮤니티 |
| 타입 검사 | 내장 | 내장, 기본 `recommended` 모드 | mypy 등 플러그인으로 확장 |
| 구현체 탐색 (`gI`) | 미지원 | 지원 (1.34.0 이상) | 기본 서버 미지원 |
| lint·import 정리 | Ruff와 함께 사용 | Ruff와 함께 사용 | 플러그인으로 확장 |
| 이 설정의 설치 경로 | 비활성화 | Mason | 사용하지 않음 |

Python의 추상 클래스·메서드에서 구현체를 찾기 위해 Basedpyright를 선택했습니다.
Mason과 LazyVim Python extra의 기존 설치·설정 경로를 사용합니다.

참고: [LazyVim Python](https://www.lazyvim.org/extras/lang/python), [Basedpyright 기능](https://docs.basedpyright.com/latest/benefits-over-pyright/pylance-features/)

### 결론

**✅ 현재 설정은 2025년 트렌드에 부합합니다:**

1. **blink.cmp**: LazyVim의 최신 기본값 사용 중
2. **LSP 서버**: 각 언어별 표준 또는 우수한 대안 사용
3. **Python**: Basedpyright가 타입 검사·구현체 탐색을, Ruff가 lint·import 정리를 담당
4. **중복 없음**: 모든 도구가 명확한 역할 분담

**Python 전환 확인**: Neovim 재시작 후 `:checkhealth vim.lsp`에서 `basedpyright`와 `ruff` 연결을 확인합니다.

## 🔌 설치된 플러그인 및 도구

### LazyVim Extras

현재 활성화된 LazyVim extras 목록:

- **formatting.prettier** - Prettier 포맷터
- **lang.docker** - Docker 파일 지원
- **lang.java** - Java 개발 환경
- **lang.json** - JSON 지원
- **lang.kotlin** - Kotlin 개발 환경
- **lang.markdown** - Markdown 지원
- **lang.python** - Python 개발 환경
- **lang.toml** - TOML 파일 지원
- **lang.typescript** - TypeScript/JavaScript 개발 환경
- **lang.yaml** - YAML 파일 지원
- **linting.eslint** - ESLint 연동 (JS/TS 저장 시 자동 수정)

### 커스텀 플러그인

| 플러그인 | 용도 | 설정 파일 |
|---------|------|-----------|
| **zbirenbaum/copilot.lua** | GitHub Copilot AI 자동완성 | `lua/plugins/copilot.lua` |
| **coder/claudecode.nvim** | Claude Code 통합 | `lua/plugins/claude-code.lua` |
| **stevearc/oil.nvim** | 파일 탐색기 / 인자 없이 실행 시 대시보드 대신 시작 화면으로 표시 | `lua/plugins/oil.lua` |
| **mfussenegger/nvim-jdtls** | Java LSP (jdtls 실행 JDK·Lombok 경로 보정) | `lua/plugins/jdtls.lua` |
| **AlexandrosAlexiou/kotlin.nvim** | Kotlin LSP(kotlin_lsp) 실행 | `lua/plugins/kotlin.lua` |
| **nvim-dap** | 디버깅 지원 | `lua/plugins/dap.lua` |
| **dlyongemallo/diffview-plus.nvim** | Git Diff 및 3-way merge UI | `lua/plugins/diffview.lua` |
| **MagicDuck/grug-far.nvim** | 여러 줄/특수문자 포함 검색·치환 (Find & Replace) | `lua/plugins/grug-far.lua` |
| **m00qek/baleia.nvim** | 로그 파일의 ANSI 색상 표시 | `lua/plugins/baleia.lua` |
| **Mofiqul/vscode.nvim** | 컬러스킴 (diff 색상 보정 포함) | `lua/plugins/theme.lua` |

### LSP 서버

| 언어 | LSP 서버 | 추가 도구 | 설정 |
|------|---------|----------|------|
| **Python** | basedpyright | ruff (linting, import 정리) | `lua/config/options.lua` + LazyVim Python extra |
| **Java** | jdtls | - | LazyVim `lang.java` extra + `lua/plugins/jdtls.lua` |
| **TypeScript/JavaScript** | vtsls | eslint (`linting.eslint` extra) | LazyVim extras + `lua/plugins/typescript.lua` |
| **JSON** | jsonls | schemastore | LazyVim extras |
| **YAML** | yamlls | - | LazyVim extras |
| **Docker** | dockerls | - | LazyVim extras |
| **Kotlin** | kotlin_lsp | - | kotlin.nvim이 실행, `lua/plugins/kotlin.lua` |
| **TOML** | taplo | - | LazyVim extras |
| **PHP** | intelephense | - | `lua/plugins/php.lua` |
| **Prisma** | prismals | - | `lua/plugins/nvim-lspconfig.lua` |
| **Dart** | dartls | - | FVM으로 실행, `lua/plugins/nvim-lspconfig.lua` |
| **Markdown** | ❌ 비활성화 | - | `lua/plugins/markdown.lua` |

### Linter & Formatter

LazyVim은 기본적으로 다음 도구들을 사용합니다:

- **conform.nvim** - 코드 포맷팅
  - Python: ruff
  - TypeScript/JavaScript: prettier
  - JSON: prettier
  - Markdown: ❌ 비활성화
  
- **nvim-lint** - 코드 린팅
  - Python: Ruff LSP가 lint, Basedpyright LSP가 타입 검사 담당
  - Markdown: ❌ 비활성화

### Copilot 설정

**사용 플러그인**:
- [zbirenbaum/copilot.lua](https://github.com/zbirenbaum/copilot.lua)

**설정 방식**:
- Copilot 제안은 커서 뒤에 ghost text(회색 인라인 텍스트)로 자동 표시
- blink.cmp completion menu에는 Copilot 제안을 넣지 않음 (LSP·경로·스니펫·버퍼만 표시)
- `<Tab>`은 Copilot 제안 적용 전용이라 blink.cmp가 가로채지 않음

**로그인 방법**:

```vim
# Neovim에서 Copilot 인증
:Copilot auth
```

브라우저가 열리고 GitHub 인증 코드 입력 화면이 나타납니다.
화면의 안내에 따라 인증 코드를 입력하면 로그인이 완료됩니다.

**상태 확인**:

```vim
# Copilot 상태 확인
:Copilot status

# Copilot 비활성화/활성화
:Copilot disable
:Copilot enable
```

**사용 방법**:

1. Insert 모드에서 코드를 작성하면 Copilot 제안이 ghost text로 표시됩니다
2. `<Tab>`으로 Copilot 제안 적용
3. `<M-]>` / `<M-[>`로 다음/이전 Copilot 제안 보기, `<C-]>`로 제안 닫기
4. completion menu는 `↑` / `↓`(또는 `<C-n>` / `<C-p>`)로 항목을 고르고 `Enter`로 적용, `<C-e>`로 닫기

**설정 파일**: `lua/plugins/copilot.lua`
