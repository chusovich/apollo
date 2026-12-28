{ lib, ... }: {
  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [ "n8n" ];

  services.n8n = {
    enable = true;
    environment = {
      N8N_PORT = 5678;
      N8N_LISTEN_ADDRESS = "127.0.0.1";
      N8N_DIAGNOSTICS_ENABLED = false;
      N8N_VERSION_NOTIFICATIONS_ENABLED = false;
    };
  };
}
