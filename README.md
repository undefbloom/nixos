# <img src="https://cdn.simpleicons.org/nixos" alt="NixOS" height="24">&nbsp;My NixOS Configuration
This is my dendritic NixOS configuration I use for all of my Nix and NixOS compatible devices

[![Built with Nix Flake](https://img.shields.io/badge/Built_with-Nix_Flake-5277C3?style=for-the-badge&logo=nixos&logoColor=white)](https://nixos.org)
[![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)](LICENSE)

# Hosts
These are all the hosts configured in this configuration, with their general hardware info:
| Name | | Type | Description | System | Special Hardware Requirements  | Backups |
| --- | --- | --- | --- | --- | --- | --- |
| arbor | 🗄️ |Server | External VPS that acts as the edge | x86_64-linux | - | ✅ |
| greenhouse | 🗄️ | Server | My old laptop, reused as the compute server | x86_64-linux | Intel GPU, TPM | ✅ |
| soil | 🗄️ | Server | Rock-5C NAS, acts as NAS and bulk storage and hosts backups | aarch64-linux | Rock 5C, eMMC Chip | ❌ |
| orchid | 💻 | Personal | [nix-darwin](https://github.com/nix-darwin/nix-darwin) on my MacBook | aarch64-darwin | MacBook | ❌ |
| moonflower | 💻 | Personal | [Jovian-NixOS](https://github.com/Jovian-Experiments/Jovian-NixOS) on my Steamdeck | x86_64-linux | Steamdeck | ❌ |

All servers are accessible via SSH on the following ports:
| Host | Port |
| --- | --- |
| arbor | 2200 (Port 22 is used for Git over SSH) |
| greenhouse | 22 |
| soil | 22 |

## Updating
To update a host a simple command is provided:
```sh
rebuild
```

## Installing
(Re-)Installing hosts is a bit more involved, since some things still need to get managed manually, besides ensuring correct hardware for some hosts. To be less verbose I will use a few icons throughout the installation guide:
| Icon | Scope |
| --- | --- |
| ♻️ | Only applies when reinstalling a host |
| ✨   | Only applies when installing and configuring a new host                                    |
| <img src="https://cdn.simpleicons.org/nixos" alt="NixOS" height="16"> | Only applies to NixOS hosts |
| 🛟                                                                      | Only applies to hosts with backups set up                            |
| 🗝️                                                                      | Only applies to hosts with TPM and LUKS enabled                            |

### 0. (♻️🛟) Preparation
Check for a recent backup with this command:
```sh
sudo restic-soil snapshots
```

### 1. Install
#### NixOS
Use the graphical NixOS installer to install the base system. I recommend partitioning the disks with Btrfs and the following hosts need to have LUKS encryption on the root and swap partitions:
- greenhouse

Keep the LUKS passphrase safe in a password manager

#### macOS ([nix-darwin](https://github.com/nix-darwin/nix-darwin))
Use the guide on their GitHub repo to install [nix-darwin](https://github.com/nix-darwin/nix-darwin)

### 2. Update the repo
Updating the repo must happen from an already set up device that also hosts the admin sops key️
- (✨) Create and configure a new host module
- (<img src="https://cdn.simpleicons.org/nixos" alt="NixOS" height="16">) Get the hardware configuration from the new host: 
```sh
nixos-generate-config --show-hardware-config
```
  - (♻️) Replace `_hardware-configuration.nix` with the new hardware configuration
  - (✨) Create and import `_hardware-configuration.nix` in the module with the hardware configuration
- (<img src="https://cdn.simpleicons.org/nixos" alt="NixOS" height="16">) Remove any `/mnt/soil` entries into the host's persistent `configuration.nix` module
- Generate an SSH host key and derive the  age key from it from the host:
```sh
sudo ssh-keygen -A
nix --extra-experimental-features 'nix-command flakes' shell nixpkgs#ssh-to-age -c ssh-to-age -i /etc/ssh/ssh_host_ed25519_key.pub
```
- Add or update the host's age key in `.sops.yaml`, then run the following command on each secrets file it uses
```sh
sops updatekeys
```
- (✨🛟) Add the host to the restic server's hosts, create its credentials in secrets/backup.yaml, and rebuild soil.
- (✨) Update this README to include the new host
- Commit and push since the hosts build from the repo itself

### 3. Build
Run the following commands to build the flake on the new host, replace `host` with the desired host module's name
```sh
sudo nix-shell --extra-experimental-features "nix-command flakes" -p git
nixos-rebuild boot --refresh --flake "git+https://tangled.org/did:plc:b4bpdmf67tugkzz67h3cdzu6#<host>"
reboot
```
If it fails to boot, choose a previous generation in the boot menu

### 4. (<img src="https://cdn.simpleicons.org/nixos" alt="NixOS" height="16"> 🗝️) Enroll the TPM
Repeat the following commands for root and swap partitions, replacing `uuid` with the respective disk UUIDs
```sh
sudo blkid -t TYPE=crypto_LUKS
sudo systemd-cryptenroll --wipe-slot=tpm2 --tpm2-device=auto --tpm2-pcrs=7 /dev/disk/by-uuid/<uuid>
```
Reboot and check if the host unlocks without the passphrases

### 5. Setup Tailscale
- (♻️) Delete the old machine in the Tailscale admin console to avoid hostname conflicts
- Start Tailscale on the host (Only needed once):
```sh
sudo tailscale up
```
- Open the printed URL, authenticate with your Tailscale account and approve the machine
- Add necessary tags to the machine according to [the section below](#Tailscale)
- Disable key expiry on server machines in the Tailscale admin console
- Check the name and connectivity with
```sh
tailscale status
```

### 6. (♻️🛟) Restore data
- Stop the affected services, restore from restic, then restart them
- Import PostgreSQL from the dump in `/var/backup/postgresql`

# Tailscale
For the hosts to properly communicate via Tailscale the following needs to be set in terms of tags on machines and access control policies:
| Host | Tag | Allowed Outgoing Policies |
| --- | --- | --- |
| arbor | tag:edge | tag:server:2222, tag:storage:8000, tag:server:80, tag:server:443, tag:server:25565, tag:server:34197 |
| greenhouse | tag:server | tag:storage:8000, tag:storage:111, tag:storage:2049, tag:storage:45876, tag:edge:45876 |
| soil | tag:storage  | - |

Personal / Admin devices do not have any tags and just use the blanket autotag to access everything

# Acknowledgements
Thanks to [Adumh00man](https://www.youtube.com/@Adumh00man) for the inspiration and guides to set up NixOS this way and also thanks to all of the projects and their contributors this config depends on:
- [NixOS](https://nixos.org/)
- [nix-darwin](https://github.com/nix-darwin/nix-darwin)
- [flake-parts](https://github.com/hercules-ci/flake-parts)
- [import-tree](https://github.com/vic/import-tree)
- [nix-wrapper-modules](https://github.com/BirdeeHub/nix-wrapper-modules)
- [sops-nix](https://github.com/Mic92/sops-nix)
- [Jovian-NixOS](https://github.com/Jovian-Experiments/Jovian-NixOS)
