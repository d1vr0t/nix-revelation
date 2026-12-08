{ pkgs, lib, modulesPath, ... }:
{
  imports = [
    (modulesPath + "/installer/cd-dvd/installation-cd-minimal.nix")
    (modulesPath + "/installer/cd-dvd/channel.nix")
  ];

  # ENGAGE preinstalled and running on the live ISO.
  services.engage = {
    enable = true;
    port = 8080;
    openFirewall = true;
  };

  environment.systemPackages = with pkgs; [ curl jq ];

  users.motd = ''

    Welcome to the ENGAGE live ISO.
    The engage HTTP service is running on :8080
    Try:   curl -s localhost:8080 | jq

  '';

  image.fileName = lib.mkForce "engage-live.iso";
}
