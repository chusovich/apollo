{ lib, ... }: {
  imports = [
    ./hardware-configuration.nix
    ./networking.nix # generated at runtime by nixos-infect
    ./netbird.nix
  ];

  # Workaround for https://github.com/NixOS/nix/issues/8502
  services.logrotate.checkConfig = false;

  boot.tmp.cleanOnBoot = true;
  zramSwap.enable = true;
  networking.hostName = "apollo";
  networking.domain = "";
  services.openssh.enable = true;

  # Keep the Beszel dashboard and initial account setup off the public network.
  services.beszel.hub.enable = true;

  users.users.root.openssh.authorizedKeys.keys = [ "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIB9ZljvmCGittBeQpOVofxmQf4cY/8gi/H3YIHTbBgWe VPS Key" ];

  system.stateVersion = "23.11";
  
}
