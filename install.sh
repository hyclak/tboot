#!/data/data/com.termux/files/usr/bin/bash
# Bootstraps a phone just far enough for Ansible to take over: sshd running on
# 8022 with controller's key, Python for Ansible's modules, and a boot script
# that brings sshd back after a reboot. Everything else (the miner, .bashrc,
# other boot scripts) comes from the os_termux and app_primo_miner roles in
# reversion-network, which also take over the files written here. Keep
# .termux/boot/start-sshd, CONTROLLER_KEY and PACKAGES in step with os_termux.
# Safe to run again.
set -euo pipefail

BASE_URL="https://raw.githubusercontent.com/hyclak/tboot/main"
CONTROLLER_KEY="ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILlWwMqI/U1L0ym99TbCRgfReJoW5Os0OY/iS0HUHmYb mhyclak@controller.reversion.org"
PACKAGES=(openssh python)

echo "==> Upgrading Termux packages..."
yes | pkg upgrade -y

echo "==> Installing ${PACKAGES[*]}..."
pkg install -y "${PACKAGES[@]}"

echo "==> Authorizing controller's SSH key..."
install -d -m 0700 ~/.ssh
touch ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
grep -qxF "$CONTROLLER_KEY" ~/.ssh/authorized_keys || echo "$CONTROLLER_KEY" >> ~/.ssh/authorized_keys

echo "==> Installing the sshd boot script..."
install -d -m 0700 ~/.termux ~/.termux/boot
curl -fsSL -o ~/.termux/boot/start-sshd "$BASE_URL/.termux/boot/start-sshd"
chmod 700 ~/.termux/boot/start-sshd

echo "==> Starting sshd..."
termux-wake-lock
pgrep -x sshd >/dev/null || sshd -E "$PREFIX/var/log/sshd.log"

cat <<DONE

Bootstrap complete. sshd is listening on port 8022.

  Termux user: $(whoami)

Next, in reversion-network:
  - add the phone to network_hosts with its Wi-Fi MAC (Settings > About phone,
    or the Wi-Fi network's details; Termux can't read it)
  - set ansible_user: $(whoami) in inventory/host_vars/<phone>/main.yml
  - add the phone under hw_hmd_vibe in inventory/hosts.yml
  - run: ansible-playbook -i inventory site.yml --tags os-termux,app-primo-miner --limit <phone>
DONE
