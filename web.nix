{
  # Tailnet-only reverse proxy for n8n. The A record for this name points at the
  # server's Tailscale IP, so only tailnet devices can reach it.
  # Certificates use a DNS-01 challenge through Cloudflare, so port 80 is not needed.
  security.acme = {
    acceptTerms = true;
    defaults.email = "caleb@husovich.com";
    certs."n8n.cloud.husovich.com" = {
      dnsProvider = "cloudflare";
      group = "nginx";
      credentialFiles = {
        "CF_DNS_API_TOKEN_FILE" = "/var/lib/secrets/cloudflare-api-token";
      };
    };
  };

  services.nginx = {
    enable = true;
    recommendedProxySettings = true;
    recommendedTlsSettings = true;
    recommendedOptimisation = true;

    virtualHosts."n8n.cloud.husovich.com" = {
      listen = [{ addr = "100.108.57.27"; port = 443; ssl = true; }];
      onlySSL = true;
      useACMEHost = "n8n.cloud.husovich.com";
      locations."/" = {
        proxyPass = "http://127.0.0.1:5678";
        proxyWebsockets = true;
      };
    };
  };

  systemd.services.nginx = {
    after = [ "tailscaled.service" ];
    wants = [ "tailscaled.service" ];
  };

  networking.firewall.interfaces."tailscale0".allowedTCPPorts = [ 443 ];

  systemd.tmpfiles.rules = [
    "d /var/lib/secrets 0700 root root -"
  ];
}
