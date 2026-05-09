#!/bin/bash
# base-hardening.sh — универсальная база для любого VPS
# Запускается ПЕРВЫМ перед любой стек-специфичной установкой
# Идемпотентно — можно запускать повторно
#
# Что делает:
#   1. Swap 4 GB
#   2. UFW firewall (22, 80, 443)
#   3. fail2ban (защита SSH)
#   4. TCP BBR + fq qdisc
#   5. journald cap 1 GB
#   6. unattended-upgrades (security патчи Ubuntu)
#   7. Base packages: curl, wget, git, htop, build-essential

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

require_root
require_supported_os

export DEBIAN_FRONTEND=noninteractive

step "[1/7] APT update + base packages"
apt-get update -qq
apt-get upgrade -y -qq -o Dpkg::Options::="--force-confold" 2>&1 | tail -3
apt_install curl wget git ufw fail2ban htop ca-certificates gnupg lsb-release \
  build-essential unzip unattended-upgrades apt-listchanges
ok "base packages installed"

step "[2/7] Swap 4 GB"
if [ ! -f /swapfile ]; then
  fallocate -l 4G /swapfile
  chmod 600 /swapfile
  mkswap /swapfile >/dev/null
  swapon /swapfile
  grep -q '/swapfile' /etc/fstab || echo '/swapfile none swap sw 0 0' >> /etc/fstab
  echo 'vm.swappiness=10' > /etc/sysctl.d/99-swap.conf
  sysctl -p /etc/sysctl.d/99-swap.conf >/dev/null
  ok "swap created"
else
  ok "swap already exists"
fi
free -h | awk '/Swap/ {print "  Swap:", $2, "total,", $3, "used"}'

step "[3/7] UFW firewall (22, 80, 443)"
# Идемпотентно: НЕ сбрасываем существующие правила (могут быть пользовательские).
# Если нужен полный reset — раскомментируй: ufw --force reset >/dev/null 2>&1
ufw default deny incoming >/dev/null
ufw default allow outgoing >/dev/null
ufw allow 22/tcp comment 'SSH' >/dev/null
ufw allow 80/tcp comment 'HTTP' >/dev/null
ufw allow 443/tcp comment 'HTTPS' >/dev/null
ufw --force enable >/dev/null
ufw status | grep -E 'Status|ALLOW'
ok "firewall up"

step "[4/7] fail2ban (SSH bruteforce protection)"
cat > /etc/fail2ban/jail.local <<'EOF'
[DEFAULT]
bantime = 3600
findtime = 600
maxretry = 5
backend = systemd

[sshd]
enabled = true
port = 22
EOF
systemctl enable --now fail2ban >/dev/null 2>&1
sleep 2
systemctl is-active fail2ban && ok "fail2ban active"

step "[5/7] TCP BBR + tuning"
cat > /etc/sysctl.d/99-bbr.conf <<'EOF'
# Modern congestion control
net.core.default_qdisc=fq
net.ipv4.tcp_congestion_control=bbr
# TCP tuning for higher throughput
net.ipv4.tcp_fastopen=3
net.core.rmem_max=16777216
net.core.wmem_max=16777216
net.ipv4.tcp_rmem=4096 87380 16777216
net.ipv4.tcp_wmem=4096 65536 16777216
EOF
sysctl --system 2>&1 | grep -E "bbr|fq" | head -3 || true
echo "  CC: $(sysctl -n net.ipv4.tcp_congestion_control)"
echo "  qdisc: $(sysctl -n net.core.default_qdisc)"
ok "BBR active"

step "[6/7] journald cap 1 GB"
mkdir -p /etc/systemd/journald.conf.d
cat > /etc/systemd/journald.conf.d/99-size.conf <<'EOF'
[Journal]
SystemMaxUse=1G
SystemMaxFileSize=100M
MaxRetentionSec=1month
ForwardToSyslog=no
EOF
systemctl restart systemd-journald
ok "journald capped at 1GB"

step "[7/7] unattended-upgrades (auto security patches)"
cat > /etc/apt/apt.conf.d/20auto-upgrades <<'EOF'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
APT::Periodic::AutocleanInterval "7";
EOF
cat > /etc/apt/apt.conf.d/50unattended-upgrades <<'EOF'
Unattended-Upgrade::Allowed-Origins {
    "${distro_id}:${distro_codename}-security";
    "${distro_id}ESMApps:${distro_codename}-apps-security";
    "${distro_id}ESM:${distro_codename}-infra-security";
};
Unattended-Upgrade::AutoFixInterruptedDpkg "true";
Unattended-Upgrade::MinimalSteps "true";
Unattended-Upgrade::Remove-Unused-Kernel-Packages "true";
Unattended-Upgrade::Remove-Unused-Dependencies "true";
Unattended-Upgrade::Automatic-Reboot "false";
Unattended-Upgrade::SyslogEnable "true";
EOF
systemctl enable --now unattended-upgrades >/dev/null 2>&1
ok "auto security upgrades active"

step "BASE HARDENING COMPLETE"
echo "Server is hardened and ready for stack-specific install."
echo "Next: run node-stack.sh / python-stack.sh / static-stack.sh / docker-stack.sh"
