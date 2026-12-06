<div align="center">

<img src="docs/images/banner.png" alt="CLAUDE RC 배너" width="640">

# Claude RC Launcher

**`claude remote-control`을 Windows Terminal에서 한 번의 클릭으로 열 수 있는, 알아보기 쉬운 전용 창으로 만들어 줍니다.**

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
![Platform: Windows](https://img.shields.io/badge/platform-Windows%2010%20%7C%2011-0078D6)
![PowerShell 5.1 | 7](https://img.shields.io/badge/PowerShell-5.1%20%7C%207-5391FE)
![Unofficial](https://img.shields.io/badge/Anthropic-%EB%B9%84%EA%B3%B5%EC%8B%9D-lightgrey)

[English](README.md) | [日本語](README.ja.md) | [简体中文](README.zh-CN.md) | **한국어**

</div>

---

## 개요

[Claude Code 원격 제어(Remote Control)](https://code.claude.com/docs)를 사용하면 PC에서 실행 중인 Claude Code 세션을 스마트폰이나 브라우저에서 조작할 수 있습니다. 다만 터미널에서 `claude remote-control` 명령이 계속 실행되는 동안에만 쓸 수 있는데, 그 터미널 탭은 실수로 닫기 쉽습니다.

**Claude RC Launcher**는 이 명령에 전용으로 쓰는, 구분하기 쉬운 자리를 만들어 줍니다.

- 전용 Windows Terminal **프로필과 창**에서 실행되므로 작업용 탭과 섞이지 않습니다.
- **바탕 화면(또는 작업 표시줄) 바로 가기**를 누르면 창이 열립니다. 이미 실행 중이면 새로 시작하지 않고 그 창을 앞으로 가져옵니다.
- Claude다운 **외형**: 따뜻한 느낌의 어두운 색 구성, 주황색 커서, 마스코트가 있는 큰 `CLAUDE RC` 배너, 전용 아이콘.

## 데모

<div align="center">
<img src="docs/images/screenshot.png" alt="Claude Remote Control 창 스크린샷" width="860">
</div>

> 스크린샷의 사용자 이름, 폴더 경로, 세션 이름, 연결 URL은 모자이크로 가렸습니다.

## 특징

- **전용 창과 프로필**: "Claude Remote Control"이 Windows Terminal의 새 탭 메뉴에 추가됩니다.
- **열거나 앞으로 가져오는 바로 가기**: 한 번 누르면 시작하고, 다시 누르면 같은 창을 앞으로 가져옵니다. 최소화되어 있어도 복원합니다.
- **안전한 설치**: 프로필은 Windows Terminal의 [JSON 조각(fragment) 확장](https://learn.microsoft.com/windows/terminal/json-fragment-extensions)으로 추가하므로, 사용자의 `settings.json`을 다시 쓰지 않습니다.
- **깔끔한 제거**: 스크립트 하나로 만든 모든 것을 지웁니다.
- **순수 PowerShell**: 컴파일된 바이너리도 추가 런타임도 없습니다. 실행하기 전에 모든 줄을 읽어 볼 수 있습니다.

## 요구 사항

| 항목 | 비고 |
| --- | --- |
| Windows 10 / 11 | Windows 11에서 개발하고 테스트했습니다 |
| [Windows Terminal](https://aka.ms/terminal) | 1.24에서 테스트했습니다 |
| [PowerShell 7](https://aka.ms/powershell) (권장) | `pwsh`가 없으면 Windows PowerShell 5.1로 대체됩니다 |
| [Claude Code](https://code.claude.com/docs) CLI | `claude`가 `PATH`에 있어야 하며, 원격 제어를 사용할 수 있는 요금제로 로그인되어 있어야 합니다(2.1.x에서 테스트) |

## 설치

```powershell
git clone https://github.com/kiryuin0121/claude-rc-launcher.git
cd claude-rc-launcher
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

`git`이 없다면 저장소 페이지에서 ZIP을 내려받아 압축을 푼 뒤, 압축을 푼 폴더 안에서 마지막 명령을 실행하세요.

먼저 확인해 보고 싶다면 `-WhatIf`를 붙이세요. 아무것도 바꾸지 않고 수행될 작업만 보여 줍니다.

설치 프로그램이 하는 일:

1. 스크립트와 아이콘을 `%LOCALAPPDATA%\claude-rc-launcher`에 복사합니다.
2. Windows Terminal 조각을 `%LOCALAPPDATA%\Microsoft\Windows Terminal\Fragments\claude-rc-launcher\`에 씁니다(프로필과 `Claude RC` 색 구성).
3. 바탕 화면에 **Claude Remote Control** 바로 가기를 만듭니다.
4. `settings.json`에 `"showTerminalTitleInTitlebar": false`가 있는 경우에만 `true`로 바꾸고 백업(`settings.json.claude-rc-backup`)을 남깁니다. 바로 가기는 창 제목으로 창을 찾기 때문에 이 설정이 필요합니다. `-NoTitlebarPatch`로 건너뛸 수 있습니다.

새 프로필이 목록에 보이지 않으면 Windows Terminal을 완전히 종료한 뒤 다시 시작하세요.

## 사용법

- **Windows Terminal에서**: 새 탭 드롭다운 메뉴에서 **Claude Remote Control**을 선택합니다.
- **바로 가기로**: 바탕 화면의 **Claude Remote Control**을 더블 클릭합니다. 나중에 다시 누르면 이미 있는 창을 앞으로 가져오기만 합니다.
- **작업 표시줄에 고정**: 바탕 화면 바로 가기를 마우스 오른쪽 버튼으로 클릭 → *추가 옵션 표시* → *작업 표시줄에 고정*. 실행 중인 창이 아니라 **바로 가기**를 고정하세요. 실행 중인 창을 고정하면 Windows Terminal 자체가 고정됩니다.

처음에는 Claude Code가 폴더를 신뢰할지, 원격 제어를 켤지 확인합니다. `y`로 답하면 Claude 모바일 앱이나 <https://claude.ai/code>에서 연결할 수 있습니다.

## 동작 방식

```
 바탕 화면 / 작업 표시줄 바로 가기
        │  powershell -WindowStyle Hidden -File open-claude-rc.ps1
        ▼
 제목이 "Claude Remote Control"인 창이 있는가? ──있음──► 복원 후 앞으로 가져오기
        │ 없음
        ▼
 wt -w new -p {프로필 GUID}   (프로필은 조각 JSON에서 옴)
        ▼
 pwsh -File rc-banner.ps1  ──►  배너 그리기  ──►  claude remote-control
```

| 파일 | 역할 |
| --- | --- |
| `install.ps1` / `uninstall.ps1` | 설치 / 제거 |
| `src/rc-banner.ps1` | 배너를 그린 뒤 `claude remote-control`을 실행 |
| `src/open-claude-rc.ps1` | 창을 열거나 기존 창을 앞으로 가져옴 |
| `assets/claude-rc.{ico,png}` | 바로 가기와 프로필에 쓰는 아이콘 |

## 사용자 지정

설치된 파일은 `%LOCALAPPDATA%\claude-rc-launcher`에 있습니다(`install.ps1`을 다시 실행하면 덮어씁니다).

- **배너 / 문구**: `rc-banner.ps1`을 편집합니다. 큰 글자는 그냥 텍스트 블록이므로, figlet 스타일 글꼴로 만든 다른 문자열로 바꿀 수 있습니다.
- **`claude remote-control` 추가 옵션**: `rc-banner.ps1`의 마지막 줄을 편집합니다(예: `claude remote-control --name "Home PC"`). 사용 가능한 옵션은 `claude remote-control --help`로 확인하세요.
- **색, 커서, 시작 폴더**: 위의 조각 폴더에 있는 `claude-rc.json`을 편집한 뒤 Windows Terminal을 다시 시작합니다. `startingDirectory`를 홈 폴더 대신 프로젝트 폴더로 지정하면 실행할 때마다 나오는 신뢰 확인도 사라집니다. Claude Code가 홈 디렉터리에 대한 신뢰는 저장하지 않기 때문입니다.
- **아이콘**: 설치하기 전에 `assets/`의 두 파일을 교체하세요.

## 제거

```powershell
powershell -ExecutionPolicy Bypass -File .\uninstall.ps1
```

조각, 설치 폴더, 바탕 화면 바로 가기를 삭제합니다. 작업 표시줄에 고정한 바로 가기는 직접 고정 해제하세요. 설치 프로그램이 제목 설정을 바꾼 경우, 되돌리고 싶을 때를 위해 백업 파일이 `settings.json` 옆에 남습니다.

## 문제 해결

<details>
<summary>고정한 아이콘을 눌러도 아무 반응이 없습니다</summary>

- 실행 중인 Windows Terminal 창이 아니라 **바로 가기**를 고정했는지 확인하세요("사용법" 참고).
- 바로 가기는 창 제목으로 창을 찾기 때문에 Windows Terminal의 `settings.json`에 `"showTerminalTitleInTitlebar": true`가 필요합니다. `install.ps1`을(`-NoTitlebarPatch` 없이) 다시 실행하거나 직접 설정하세요.
</details>

<details>
<summary>새 탭 메뉴에 프로필이 보이지 않습니다</summary>

모든 Windows Terminal 창을 닫고 다시 시작하세요. 조각은 Windows Terminal이 설정을 불러올 때 읽힙니다.
</details>

<details>
<summary>배너가 깨지거나 정렬이 맞지 않습니다</summary>

큰 글자에는 블록 문자와 상자 그리기 문자를 사용합니다. 기본 Cascadia Mono처럼 이 문자들을 포함한 고정폭 글꼴을 사용하세요. 이 문자가 없거나 두 배 너비로 그리는 글꼴(일부 픽셀/도트 글꼴이 그렇습니다)은 로고를 일그러뜨릴 수 있습니다.
</details>

<details>
<summary>작업 표시줄 아이콘이 이전 것이거나 기본 아이콘으로 보입니다</summary>

바로 가기를 고정 해제한 뒤 다시 고정하세요. 참고로 **실행 중인 창**의 버튼은 항상 Windows Terminal 아이콘으로 표시됩니다. 이는 Windows Terminal의 제한 사항입니다.
</details>

<details>
<summary>실행할 때마다 "이 폴더를 신뢰하시겠습니까?"가 나옵니다</summary>

기본 작업 폴더가 홈 디렉터리인데, Claude Code는 홈 디렉터리에 대한 신뢰를 저장하지 않습니다. `claude-rc.json`의 `startingDirectory`를 프로젝트 폴더로 바꾸고 한 번만 `y`로 답하세요.
</details>

## 기여하기

이슈와 풀 리퀘스트를 환영합니다. 스크립트는 Windows PowerShell 5.1과 PowerShell 7 모두에서 동작하도록 유지하고, **BOM이 있는 UTF-8**로 저장해 주세요(배너에 ASCII가 아닌 문자가 들어 있습니다). 스크린샷을 추가할 때는 개인 정보를 모자이크로 가려 주세요.

## 면책 조항

이 프로젝트는 **비공식 커뮤니티 프로젝트**입니다. Anthropic과 관련이 없으며, Anthropic의 승인이나 후원을 받지 않았습니다. "Claude", "Claude Code" 및 관련 이름, 로고, 마스코트는 Anthropic의 상표 또는 자산입니다. `assets/`의 아이콘과 배너에 그려진 마스코트는 Anthropic의 작품에서 파생되었으며 편의를 위해 제공되는 것으로, MIT 라이선스의 적용 대상이 **아닙니다**. 사용하고 싶지 않다면 `assets/`의 파일과 `src/rc-banner.ps1`의 마스코트 줄을 교체하세요. 권리자께서 삭제를 원하시면 이슈로 알려 주세요.

## 라이선스

스크립트와 문서는 [MIT](LICENSE)입니다(적용 범위는 라이선스 파일의 안내를 참고하세요).

## 감사의 말

- [Windows Terminal](https://github.com/microsoft/terminal)과 JSON 조각 확장.
- 배너의 큰 글자는 figlet 스타일 블록 글꼴인 "ANSI Shadow"로 만들었습니다.
