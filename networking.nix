{ lib, ... }: {
  # This file was populated at runtime with the networking
  # details gathered from the active system.
  networking = {
    nameservers = [ "8.8.8.8"
 ];
    defaultGateway = "77.216.128.1";
    defaultGateway6 = {
      address = "fe80::1";
      interface = "eth0";
    };
    dhcpcd.enable = false;
    usePredictableInterfaceNames = lib.mkForce false;
    interfaces = {
      eth0 = {
        ipv4.addresses = [
          { address="77.216.222.164"; prefixLength=17; }
        ];
        ipv6.addresses = [
          { address="2a02:c207:2382:6559::1"; prefixLength=64; }
{ address="fe80::250:56ff:fe6a:7276"; prefixLength=64; }
        ];
        ipv4.routes = [ { address = "77.216.128.1"; prefixLength = 32; } ];
        ipv6.routes = [ { address = "fe80::1"; prefixLength = 128; } ];
      };
      
    };
  };
  services.udev.extraRules = ''
    ATTR{address}=="00:50:56:6a:72:76", NAME="eth0"
    
  '';
}
