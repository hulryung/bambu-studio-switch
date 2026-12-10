#!/bin/bash
#
# bambu-switch 설치 스크립트
#
#   저장소에서:   ./install.sh
#   한 줄 설치:   curl -fsSL https://raw.githubusercontent.com/hulryung/bambu-studio-switch/main/install.sh | bash
#
# BIN_DIR 로 설치 위치를 바꿀 수 있습니다 (기본: ~/.local/bin).
#
set -euo pipefail

REPO_RAW="https://raw.githubusercontent.com/hulryung/bambu-studio-switch/main"
BIN_DIR="${BIN_DIR:-$HOME/.local/bin}"
DEST="$BIN_DIR/bambu-switch"

[[ "$(uname)" == "Darwin" ]] || { echo "macOS 전용입니다." >&2; exit 1; }

mkdir -p "$BIN_DIR"
here="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || true)"
if [[ -n "$here" && -f "$here/bambu-switch" ]]; then
    install -m 755 "$here/bambu-switch" "$DEST"
else
    tmp="$(mktemp)"
    curl -fsSL "$REPO_RAW/bambu-switch" -o "$tmp"
    install -m 755 "$tmp" "$DEST"
    rm -f "$tmp"
fi
echo "설치 완료: $DEST ($("$DEST" version))"

case ":$PATH:" in
    *":$BIN_DIR:"*) ;;
    *)
        echo
        echo "※ $BIN_DIR 가 PATH 에 없습니다. ~/.zshrc 에 아래 줄을 추가하세요:"
        echo "    export PATH=\"$BIN_DIR:\$PATH\""
        ;;
esac

cat <<'EOF'

처음 쓰는 경우:
  bambu-switch init work      # 지금 로그인된 계정을 'work' 프로필로
  bambu-switch add home       # 'home' 프로필 추가
  bambu-switch home           # 전환 후 집 계정으로 한 번 로그인
  bambu-switch app            # 더블클릭용 런처 앱 만들기 (~/Applications)
EOF
