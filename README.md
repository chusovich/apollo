# apollo

NixOS configuration for the `apollo` VPS. It runs a self-hosted NetBird server (`netbird.husovich.com`) and is also a NetBird peer.

## Modules

- `configuration.nix`: base system, SSH, Beszel hub, and the `nix-core` modules imported in `flake.nix`
- `netbird.nix`: NetBird server stack (management, signal, dashboard, coturn) behind nginx with ACME
- `networking.nix`: static network configuration for the VPS

## Secrets (host-local files)

The NetBird modules read secret files directly from the server. Their contents are not stored in this repository or embedded in the Nix store:

| Path | Read by | Contents |
| --- | --- | --- |
| `/var/lib/netbird-secrets/mgmt-datastore-key` | `netbird-management` (`DataStoreEncryptionKey`) | Random 32-byte key, base64-encoded, as one plain line |
| `/var/lib/netbird-secrets/turn-secret` | `netbird-management` (`TURNConfig.Secret`) | Random 32-byte value, base64-encoded, as one plain line |
| `/var/lib/netbird-secrets/coturn-password` | `coturn` and `netbird-management` (TURN password) | Random 32-byte value, base64-encoded, as one plain line |
| `/var/lib/netbird-secrets/setup-key` | Peer client, once configured (`login.setupKeyFile`) | NetBird setup key from the dashboard, as one plain line. Add after the server is running. |

### Set up the server

Create the directory on the server with root-only access:

```sh
sudo install -d -o root -g root -m 0700 /var/lib/netbird-secrets
```

Generate the three random secrets. Each command writes a new random value, so run it once per file:

```sh
sudo sh -c 'umask 077; head -c 32 /dev/urandom | base64 > /var/lib/netbird-secrets/mgmt-datastore-key'
sudo sh -c 'umask 077; head -c 32 /dev/urandom | base64 > /var/lib/netbird-secrets/turn-secret'
sudo sh -c 'umask 077; head -c 32 /dev/urandom | base64 > /var/lib/netbird-secrets/coturn-password'
```

Set ownership and permissions, then verify them:

```sh
sudo chown root:root /var/lib/netbird-secrets/*
sudo chmod 0400 /var/lib/netbird-secrets/*
sudo stat -c '%U:%G %a %n' /var/lib/netbird-secrets /var/lib/netbird-secrets/*
```

The directory should be `root:root` mode `700`; each file should be `root:root` mode `400`. Create these files before activating the NixOS configuration.

Do not regenerate `mgmt-datastore-key` or `turn-secret` after the server has started. Changing them makes existing data unreadable. Keep backups outside the Nix store and repository. Anyone with root access to the server can read these files.

### Add the peer setup key

After the NetBird server is running, create a setup key in the dashboard and store it as the peer's key:

```sh
sudo sh -c 'umask 077; printf "%s\n" "<setup key>" > /var/lib/netbird-secrets/setup-key'
sudo chown root:root /var/lib/netbird-secrets/setup-key
sudo chmod 0400 /var/lib/netbird-secrets/setup-key
```

Replace `<setup key>` with the key from the dashboard. Use `sudoedit` instead if you don't want the key in your shell history.

## Deploy

```sh
just dry
just test
just switch
```
