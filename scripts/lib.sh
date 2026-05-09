#!/bin/bash
# Общие хелперы для всех скриптов deploy-to-vps
# Подключение: source "$(dirname "$0")/lib.sh"

set -euo pipefail

# Цветной вывод
COLOR_RESET='\033[0m'
COLOR_GREEN='\033[32m'
COLOR_YELLOW='\033[33m'
COLOR_RED='\033[31m'
COLOR_CYAN='\033[36m'

step() {
  echo -e "\n${COLOR_CYAN}=== $* ===${COLOR_RESET}"
}

ok() {
  echo -e "${COLOR_GREEN}✓${COLOR_RESET} $*"
}

warn() {
  echo -e "${COLOR_YELLOW}⚠${COLOR_RESET}  $*"
}

err() {
  echo -e "${COLOR_RED}✗${COLOR_RESET} $*" >&2
}

die() {
  err "$*"
  exit 1
}

require_root() {
  [ "$(id -u)" -eq 0 ] || die "Этот скрипт должен запускаться от root"
}

require_command() {
  command -v "$1" >/dev/null 2>&1 || die "Не найдена команда: $1"
}

apt_install() {
  export DEBIAN_FRONTEND=noninteractive
  apt-get install -y -qq -o Dpkg::Options::="--force-confold" "$@" 2>&1 | tail -3
}

# Проверка что мы на Ubuntu 22.04+ или Debian 12+
require_supported_os() {
  local id codename
  if [ -f /etc/os-release ]; then
    . /etc/os-release
    id="${ID:-unknown}"
    codename="${VERSION_CODENAME:-unknown}"
  fi
  case "$id" in
    ubuntu|debian) ok "OS: $id $codename" ;;
    *) die "Поддерживается только Ubuntu/Debian. Текущая ОС: $id" ;;
  esac
}

# Создать или обновить файл-конфиг с заголовком
write_managed_file() {
  local path="$1" content="$2"
  cat > "$path" <<EOF
# AUTO-MANAGED by deploy-to-vps skill
# Edits may be overwritten on next run
$content
EOF
}
