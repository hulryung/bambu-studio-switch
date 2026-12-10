# bambu-switch

Switch between multiple Bambu Lab accounts in Bambu Studio on macOS without logging in again (and doing 2FA) every time. [English summary below](#english).

macOS용 Bambu Studio에서 **여러 Bambu Lab 계정을 다시 로그인하지 않고 전환**하는 도구입니다.
회사 계정과 집 계정이 따로 있을 때, 계정을 바꿀 때마다 로그아웃하고 2단계 인증까지 다시 거치는 번거로움을 없앱니다.

> Bambu Lab과 관계없는 비공식 도구입니다.

## 동작 방식

Bambu Studio는 모든 데이터(로그인 세션 포함)를 `~/Library/Application Support/BambuStudio/` 한 곳에만 저장하고, 이 위치는 바꿀 수 없습니다. 그래서 이 폴더를 **심볼릭 링크**로 바꾸고, 전환할 때 링크가 가리키는 대상만 바꿉니다.

```
~/Library/Application Support/
  BambuStudio  ->  BambuStudio-work    (전환할 때 대상만 바뀜)
  BambuStudio-work/                    회사 계정: 로그인 세션 + 설정
  BambuStudio-home/                    집 계정
  BambuStudio.shared/                  plugins, hms, log (모든 프로필이 같이 씀)
                                       backup-*/ (init 할 때 설정 백업)
```

- 로그인 세션은 `BambuNetworkEngine.conf`(암호화된 파일)에 저장되므로, 프로필마다 한 번만 로그인하면 됩니다.
- 용량이 큰 `plugins`, `hms`, `log`(합쳐서 수백 MB)는 공유 폴더에 하나만 둡니다.
- 새 프로필은 지금 쓰는 프로필의 앱 설정(언어, 화면, 프리셋 선택 등)을 복사해서 만듭니다. 로그인 정보, 프린터 LAN 접속 코드, 계정별 프리셋은 빼고 복사하므로, 플러그인을 다시 받거나 초기 설정을 다시 할 필요가 없습니다.
- 전환할 때 최근 프로젝트 목록도 함께 옮겨집니다.

## 설치

```bash
curl -fsSL https://raw.githubusercontent.com/hulryung/bambu-studio-switch/main/install.sh | bash
```

또는 저장소를 받아서 설치합니다.

```bash
git clone https://github.com/hulryung/bambu-studio-switch.git
cd bambu-studio-switch
./install.sh
```

`~/.local/bin/bambu-switch`에 설치됩니다. 다른 위치에 설치하려면 `BIN_DIR=/usr/local/bin ./install.sh`처럼 실행하세요.

## 처음 설정

Bambu Studio에 회사 계정으로 로그인되어 있다고 가정합니다.

```bash
bambu-switch init work      # 지금 데이터를 'work' 프로필로 옮김 (실행 중이면 Bambu Studio를 종료함)
bambu-switch add home       # 'home' 프로필 추가
bambu-switch home           # 'home'으로 전환 → Bambu Studio가 뜨면 집 계정으로 한 번 로그인
bambu-switch app            # 더블클릭용 런처 앱 만들기
```

이후에는 로그인할 필요가 없습니다.

## 쉽게 쓰는 방법

**1. 런처 앱 (추천)**

`bambu-switch app`을 실행하면 프로필마다 `~/Applications/Bambu Studio - <이름>.app`이 만들어집니다. 아이콘은 Bambu Studio 아이콘을 씁니다.

- Spotlight(⌘Space)나 Raycast, Alfred 같은 런처에서 `bambu`를 입력해 고르거나
- Dock에 끌어다 두고 클릭하면

Bambu Studio를 종료하고, 해당 계정으로 바꾼 뒤 다시 실행합니다.

<img src="docs/launcher-search.png" alt="런처에서 bambu를 검색하면 Bambu Studio - home, Bambu Studio - work가 함께 나온다" width="600">
 처음 실행할 때 macOS가 "Bambu Studio를 제어하도록 허용할지" 물으면 허용하세요(Bambu Studio를 정상 종료하는 데 필요합니다).

**2. 메뉴에서 고르기**

인자 없이 `bambu-switch`만 입력하면 번호로 고르는 메뉴가 나옵니다.

```
$ bambu-switch
Bambu Studio 프로필 (현재: work)
  1) home
  2) work (사용 중)
번호 선택 (Enter=취소): 1
```

**3. 명령어로 바로**

```bash
bambu-switch home
bambu-switch work
```

## 명령어

| 명령 | 설명 |
|---|---|
| `bambu-switch` | 번호로 프로필을 골라 전환 |
| `bambu-switch <이름>` | 해당 프로필로 전환 (Bambu Studio를 종료했다가 다시 실행) |
| `bambu-switch init <이름>` | 지금 데이터를 프로필로 옮기고 관리 시작 |
| `bambu-switch add <이름>` | 새 프로필 추가 (로그인 정보를 뺀 현재 설정 복사) |
| `bambu-switch app [이름]` | 런처 앱 생성 (이름을 생략하면 모든 프로필) |
| `bambu-switch list` | 프로필 목록과 로그인 정보 저장 여부 |
| `bambu-switch status` | 현재 프로필과 실행 상태 |
| `bambu-switch delete <이름>` | 프로필 삭제 (사용 중인 프로필은 삭제할 수 없음) |
| `bambu-switch restore` | 원래 구조(일반 폴더)로 되돌리기 |

옵션
- `--no-launch`: 전환한 뒤 Bambu Studio를 실행하지 않음
- `--force`: 30초 안에 정상 종료되지 않으면 강제 종료

## 주의할 점

- **Bambu Studio는 반드시 종료한 상태에서 전환해야 합니다.** 이 스크립트는 정상 종료를 요청한 뒤 기다립니다. 저장하지 않은 프로젝트가 있으면 저장 여부 창이 뜨므로 처리해 주세요. 30초 안에 종료되지 않으면 강제 종료하지 않고 멈춥니다.
- 두 계정을 **동시에** 실행할 수는 없습니다.
- 로그인 세션이 서버 쪽에서 만료되면 그 프로필에서 다시 로그인해야 할 수 있습니다.
- Bambu Studio 업데이트가 `plugins` 등의 링크를 일반 폴더로 바꾸면, 전환할 때 경고만 하고 데이터는 건드리지 않습니다.
- Bambu Studio Beta(`BambuStudioBeta` 폴더)는 대상이 아닙니다.

## 되돌리기

```bash
bambu-switch restore          # 현재 프로필을 다시 일반 BambuStudio 폴더로
rm ~/.local/bin/bambu-switch
```

다른 프로필 폴더(`BambuStudio-*`)와 백업이 들어 있는 `BambuStudio.shared`는 남겨 두므로, 필요 없으면 직접 지우세요.

## 참고

아이디어는 다음 두 프로젝트에서 얻었습니다.
- [c0ryd/bamboo-switch](https://github.com/c0ryd/bamboo-switch)
- [shotaroymk/bambu-account-switcher](https://github.com/shotaroymk/bambu-account-switcher)

이 도구는 위 방식에 공유 폴더, 계정 정보를 뺀 설정 복사, 정상 종료 대기, 런처 앱을 더했습니다.

---

## English

`bambu-switch` turns `~/Library/Application Support/BambuStudio` into a symlink and points it at one folder per account (`BambuStudio-<name>`), so each account keeps its own login session. The large `plugins`, `hms` and `log` folders live once in `BambuStudio.shared/` and every profile uses them. New profiles copy your current app settings but leave out the login, printer access codes and per-account presets.

```bash
curl -fsSL https://raw.githubusercontent.com/hulryung/bambu-studio-switch/main/install.sh | bash
bambu-switch init work     # current data becomes the 'work' profile
bambu-switch add home      # add a profile, then: bambu-switch home, and log in once
bambu-switch app           # create ~/Applications/Bambu Studio - <name>.app launchers
```

macOS only. Not affiliated with Bambu Lab. MIT license.
