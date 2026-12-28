# apollo

NixOS configuration for the `apollo` VPS.

## Modules

- `configuration.nix`: base system, hardened SSH (public keys only), Tailscale, Beszel hub
- `disko-config.nix`: declarative disk layout (BIOS GRUB boot partition and a single ext4 root)
- `hardware-configuration.nix`: QEMU guest profile and initrd drivers
- `networking.nix`: static network configuration for the VPS
- `n8n.nix`: n8n workflow automation, listening on `127.0.0.1:5678` only
- `web.nix`: nginx reverse proxy for `https://n8n.cloud.husovich.com`, bound to the Tailscale IP, with a Let's Encrypt certificate from a Cloudflare DNS-01 challenge

`flake.nix` imports the `nix-core` modules `common`, `docker`, `prometheus-exporters`, `tailscale`, and `ai`. The Beszel agent module is intentionally not imported.

## Optional: Tailscale

Tailscale is installed but does not enroll on its own. To enroll Apollo, run the following on the server with a Tailscale auth key:

```sh
sudo tailscale up --reset --ssh --advertise-tags=tag:server --auth-key=<key>
```

Tailscale SSH (`--ssh`) is enabled once the node is enrolled.

## Install (replaces the existing VPS)

This wipes the disk. Before starting:

1. Take a provider snapshot or a restorable backup of the current VPS.
2. Confirm that console or rescue access works in the provider panel.
3. Confirm that the SSH key declared in `configuration.nix` matches a private key you hold.

Set the target variables. `$HOST` is the server's public IPv4 address.

```sh
export HOST=<ipv4>
export KEY=<path to private key>
```

### 1. Boot the RAM installer (kexec)

```sh
nix run github:nix-community/nixos-anywhere/1.14.0 -- \
  --flake .#apollo --build-on local --no-use-machine-substituters \
  --phases kexec -i "$KEY" --target-host "root@$HOST"
```

This does not format anything. It is the checkpoint for verifying the installer.

### 2. Verify the installer before formatting

Connect with normal host-key checking:

```sh
ssh -i "$KEY" root@$HOST grep VARIANT_ID /etc/os-release
ssh -i "$KEY" root@$HOST ip -br addr
ssh -i "$KEY" root@$HOST ip route
ssh -i "$KEY" root@$HOST cat /etc/resolv.conf
ssh -i "$KEY" root@$HOST "ls -l /dev/disk/by-id/scsi-0QEMU_QEMU_HARDDISK_drive-scsi0 && lsblk -b -d -o NAME,SIZE && swapon --show"
```

Expected results:

- `VARIANT_ID=installer`
- IPv4 and IPv6 addresses and routes match `networking.nix`
- `/dev/disk/by-id/scsi-0QEMU_QEMU_HARDDISK_drive-scsi0` resolves to `/dev/sda`, which is 100 GiB
- No swap is active on that disk

Stop if anything differs.

### 3. Partition, format, and install

```sh
nix run github:nix-community/nixos-anywhere/1.14.0 -- \
  --flake .#apollo --build-on local --no-use-machine-substituters \
  --phases disko,install -i "$KEY" --target-host "root@$HOST"
```

Do not run this step if the VPS has rebooted back into the old system.

### 4. Reboot and verify

Reboot the server from the provider console. Then check the new SSH host key on the console and compare it with the fingerprint you record:

```sh
ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
```

Add the verified key to `known_hosts`, then confirm login:

```sh
ssh root@$HOST
```

### 5. Deploy from the repo

From a workstation checkout, build locally and deploy to the VPS over Tailscale:

```sh
just deploy
```

The target defaults to `root@mercury`. Override it with `just --set vps <user@name> deploy`.

Alternatively, on Apollo, clone this repo at the intended ref and run:

```sh
just dry
just test
just switch
```
