{ engagePackage }:
{ config, lib, pkgs, ... }:
let
  cfg = config.services.engage;
in {
  options.services.engage = {
    enable = lib.mkEnableOption "ENGAGE demo HTTP service";
    port = lib.mkOption {
      type = lib.types.port;
      default = 8080;
      description = "TCP port to listen on.";
    };
    openFirewall = lib.mkOption {
      type = lib.types.bool;
      default = false;
    };
  };

  config = lib.mkIf cfg.enable {
    users.users.engage = {
      isSystemUser = true;
      group = "engage";
    };
    users.groups.engage = { };

    systemd.services.engage = {
      description = "ENGAGE demo HTTP service";
      wantedBy = [ "multi-user.target" ];
      after = [ "network.target" ];
      environment.PORT = toString cfg.port;
      serviceConfig = {
        ExecStart = "${engagePackage}/bin/engage-serve";
        User = "engage";
        Group = "engage";
        Restart = "on-failure";
        DynamicUser = false;
        ProtectSystem = "strict";
        ProtectHome = true;
        PrivateTmp = true;
        NoNewPrivileges = true;
      };
    };

    networking.firewall.allowedTCPPorts = lib.mkIf cfg.openFirewall [ cfg.port ];
  };
}
