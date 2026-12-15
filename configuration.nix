{

  imports = [
    ./hardware-configuration.nix
    ./networking.nix
  ];

  # Workaround for https://github.com/NixOS/nix/issues/8502
  services.logrotate.checkConfig = false;

  boot.tmp.cleanOnBoot = true;
  zramSwap.enable = true;
  
  networking.hostName = "apollo";
  networking.domain = "";

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
    };
  };

  # Tailscale stays installed but does not enroll until an auth key is configured.
  # Tailscale SSH (--ssh) applies once enrolled.
  services.tailscale.authKeyFile = null;

  # Keep the Beszel dashboard and initial account setup off the public network.
  services.beszel.hub.enable = true;

  users.users.root.openssh.authorizedKeys.keys = [ "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIB9ZljvmCGittBeQpOVofxmQf4cY/8gi/H3YIHTbBgWe VPS Key" ];

  system.stateVersion = "23.11";
}
