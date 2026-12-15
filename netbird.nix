{ ... }:
let
  domain = "netbird.husovich.com";
  secrets = "/var/lib/netbird-secrets";
in
{
  services.netbird.server = {
    enable = true;
    inherit domain;
    enableNginx = true;

    coturn = {
      enable = true;
      passwordFile = "${secrets}/coturn-password";
    };

    management = {
      oidcConfigEndpoint = "https://${domain}/oauth2/.well-known/openid-configuration";

      settings = {
        DataStoreEncryptionKey._secret = "${secrets}/mgmt-datastore-key";
        TURNConfig.Secret._secret = "${secrets}/turn-secret";

        EmbeddedIdP = {
          Enabled = true;
          Issuer = "https://${domain}/oauth2";
          DashboardRedirectURIs = [
            "https://${domain}/nb-auth"
            "https://${domain}/nb-silent-auth"
          ];
          Storage = {
            Type = "sqlite3";
            Config.File = "/var/lib/netbird-mgmt/idp.db";
          };
        };
      };
    };

    dashboard.settings = {
      AUTH_AUTHORITY = "https://${domain}/oauth2";
      AUTH_CLIENT_ID = "netbird-dashboard";
      AUTH_AUDIENCE = "netbird-dashboard";
      AUTH_REDIRECT_URI = "/nb-auth";
      AUTH_SILENT_REDIRECT_URI = "/nb-silent-auth";
    };
  };

  security.acme = {
    acceptTerms = true;
    defaults.email = "calebmhusovich@gmail.com";
  };

  networking.firewall.allowedTCPPorts = [ 80 443 ];
}
