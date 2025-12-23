{
  modulesPath,
  lib,
  pkgs,
  ...
} @ args:
{
  services.k3s.role = "client";
}
