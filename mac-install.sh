#!/bin/bash
set -e

echo "=== Neovim config bootstrap (macOS) ==="

brew install ripgrep fd fzf

# Python (Mason의 basedpyright 설치용 가상환경 생성)
command -v python3 &>/dev/null || brew install python

# Node.js (vtsls, prismals 등 Mason LSP)
command -v node &>/dev/null || brew install node

# Java 21 + 25 (jdtls는 25 미만에서 번들을 로드하지 못해 exit code 13으로 종료하고,
# kotlin_lsp는 21에서 동작하므로 두 버전을 함께 설치한다)
/usr/libexec/java_home -v 21 &>/dev/null || brew install --cask temurin@21
/usr/libexec/java_home -v 25+ &>/dev/null || brew install --cask temurin@25

# uv (Python 디버깅의 dap-python에서 사용)
command -v uv &>/dev/null || brew install uv

echo "=== Deps installed ==="
