{ lib, ... }: {
  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [ "n8n" ];

  services.n8n = {
    enable = true;
    environment = {
      N8N_PORT = 5678;
      N8N_LISTEN_ADDRESS = "127.0.0.1";
      N8N_PROTOCOL = "https";
      N8N_HOST = "n8n.cloud.husovich.com";
      N8N_EDITOR_BASE_URL = "https://n8n.cloud.husovich.com/";
      WEBHOOK_URL = "https://n8n.cloud.husovich.com/";
      N8N_PROXY_HOPS = 1;
      N8N_DIAGNOSTICS_ENABLED = false;
      N8N_VERSION_NOTIFICATIONS_ENABLED = false;
    };
  };
}
