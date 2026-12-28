{

  imports = [
    ./hardware-configuration.nix
    ./networking.nix
    ./n8n.nix
    ./web.nix
  ];

  # Workaround for https://github.com/NixOS/nix/issues/8502
  services.logrotate.checkConfig = false;

  boot.tmp.cleanOnBoot = true;
  zramSwap.enable = true;
  
  networking.hostName = "mercury";
  networking.domain = "";

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
    };
  };

  services.tailscale = {
    # Applied by tailscaled-set on every tailscaled start, including when
    # the node is already logged in.
    extraSetFlags = [
      "--accept-routes=true"
    ];
  };

  users.users.root.openssh.authorizedKeys.keys = [ "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIB9ZljvmCGittBeQpOVofxmQf4cY/8gi/H3YIHTbBgWe VPS Key" ];

  system.stateVersion = "23.11";
}
