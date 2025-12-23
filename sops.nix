{
  config,
  lib,
}: {
  sops = {
    defaultSopsFile = ./secrets.enc.yaml;
    secrets.K3STOKEN = {};
  };
}
