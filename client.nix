{
  modulesPath,
  lib,
  pkgs,
  ...
} @ args: {
  services.k3s.role = "client";
  services.k3s.serverAddr = "https://192.168.1.10:6443";
}
