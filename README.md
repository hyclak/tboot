# tboot

Bootstraps an Android phone running [Termux](https://termux.dev) far enough for
Ansible to manage it: sshd on port 8022 with controller's SSH key, Python for
Ansible's modules, and a [Termux:Boot](https://github.com/termux/termux-boot)
script that starts sshd at boot.

Everything after that, mining included, comes from the `os_termux` and
`app_primo_miner` roles in reversion-network. Those roles take over the files
this installer writes, so `install.sh` and `.termux/boot/start-sshd` must stay in
step with `os_termux` (its README lists what's shared).

## 1. Install the apps

Install Termux and Termux:Boot from the same source. Termux plugins only work
with a Termux build signed by the same key.

- [Termux](https://github.com/termux/termux-app/releases)
- [Termux:Boot](https://github.com/termux/termux-boot/releases)

![](images/Screenshot_20250109_201549_Termux_Boot.png)

## 2. Prepare the phone (by hand: none of this can be scripted)

- Open **Termux:Boot** once and allow what it asks for. It only runs boot
  scripts after it has been opened once.

  ![](images/Screenshot_20250109_201613_TermuxBoot.png)

- Open **Termux** once and allow what it asks for.

  ![](images/Screenshot_20250109_203143_Termux.png)

- In **Settings > Apps**, set the battery usage of both **Termux:Boot** and
  **Termux** to **Unrestricted** (or **Not optimized**).

  ![](images/Screenshot_20250109_202352_Settings.png)
  ![](images/Screenshot_20250109_202414_Settings.png)

- Turn on **Display over other apps** (**Appear on top**) for **Termux**. The
  boot script that opens the terminal needs it.

  ![](images/Screenshot_20250109_212656_Settings.jpg)

- Join the Wi-Fi network and set its privacy option to **Use device MAC**, so
  the phone keeps the address its DHCP reservation is tied to. Note the MAC:
  Termux isn't allowed to read it.

## 3. Run the installer

In Termux:

```
curl -fsSL https://raw.githubusercontent.com/hyclak/tboot/main/install.sh | bash
```

It prints the phone's Termux user (`u0_aNNN`) at the end. sshd is already
running, so there's no need to reboot.

## 4. Hand over to Ansible

In reversion-network, add the phone to `network_hosts` (with the MAC), set
`ansible_user` in its `host_vars`, add it under `hw_hmd_vibe` in
`inventory/hosts.yml`, and run:

```
ansible-playbook -i inventory site.yml --tags os-termux,app-primo-miner --limit <phone>
```
