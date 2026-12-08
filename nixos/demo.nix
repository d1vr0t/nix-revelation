{ pkgs, modulesPath, ... }:
{
  imports = [ (modulesPath + "/virtualisation/qemu-vm.nix") ];
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  services.engage = {
    enable = true;
    port = 8080;
    openFirewall = true;
  };
  console.keyMap = "de";
  i18n.defaultLocale = "de_DE.UTF-8";

  # VM-only: forward guest 8080 -> host 8080 so you can `curl localhost:8080`.
  virtualisation = {
    graphics = true;
    memorySize = 8192;
    diskSize = 16384;
    forwardPorts = [
      {
        from = "host";
        host.port = 8080;
        guest.port = 8080;
      }
    ];
  };

  # Convenience for demo
  services.getty.autologinUser = "root";
  users.users.root.initialPassword = "nixos";
  environment.systemPackages = with pkgs; [
    curl
    jq
  ];

  system.stateVersion = "26.11";
}
