{
  inputs,
  modulesPath,
  lib,
  config,
  pkgs,
  ...
} @ args:
{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
    (modulesPath + "/profiles/qemu-guest.nix")
    # inputs.sops-nix.nixosModules.sops
    ./disk-config.nix
    ./hardware-configuration.nix
  ];
  boot.loader.grub = {
    # no need to set devices, disko will add all devices that have a EF02 partition to the list already
    # devices = [ ];
    efiSupport = true;
    efiInstallAsRemovable = true;
  };
  services.openssh.enable = true;

  # vscode/ium
  services.vscode-server = {
    enable = true;
    enableFHS = true;
  };

  #k3S
  services.k3s = {
    enable = true;
    disable = [];
    # role = "server"; set in specific config
    tokenFile = config.sops.secrets.K3STOKEN.path;

    extraFlags = toString [
      "--flannel-ipv6-masq"
      "--cluster-cidr=10.42.0.0/16,2001:db8:42::/56"
      "--service-cidr=10.43.0.0/16,2001:db8:43::/112"
      "--kubelet-arg=\"node-ip=::\""
    ];
  };

  networking = {
    enableIPv6 = true;
  };

  boot.kernel.sysctl = {
    "net.ipv6.conf.all.accept_ra" = 2;
    "net.ipv6.conf.all.forwarding" = 1;
    "net.ipv6.conf.default.forwarding" = 1;
  };

  # enable nfs
  boot.supportedFilesystems = [ "nfs" ];
  services.rpcbind.enable = true;

  # enable flakes 
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  #config secrets
  sops = {
    defaultSopsFile = ./secrets.enc.yaml;
    defaultSopsFormat = "yaml";
    age.keyFile = "/root/.config/sops/age/keys.txt";
    secrets.K3STOKEN = {};
  };

  environment.systemPackages = with pkgs; map lib.lowPrio [
    ripgrep
    kakoune
    fzf
    fd
    curl
    gitMinimal
    unixtools.netstat
    sops
    pciutils
    kubernetes-helm
    cilium-cli
    tmux
    bat
    wireguard-tools
    tcpdump
  ] ++
  # kubernetes
  [
    kompose
    kubectl
    kubernetes
  ];

  users.users.root.openssh.authorizedKeys.keys =
  [
    # change this to your ssh key
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBr+R5mo4Vjfta0o2F+agRASg4iC6wIdJPAKbfIKlsVW ilian@legionOfNix"
    "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQDsfxsqb12Xl2Y66XsEzxlS2QEh40cEFd4DO3lOgJOSvJHpGSZ+al4GiJG8hJhvbe+aWLK0LY+Hb0FzA5ptpmSux9CKnkG2lFq487Kdik1OM9KIlzDeIe4je3fWWSli0btgX0ih38ENZzDH1ZptMqJfdlpIvVyWDkWj9j35A6y3EjfgjiWm/Yd6ZRSgITKqjSJ2hnhRr3yApZexWoj7PuxYydiCIOjabVP8WT9KZG/K8QxOVfpHU6uO3UYISwSpy5euST99m3W3QIrwN8aLgOEFjZ3nUnfj7bB28TS+Yz+ZK3+Ls5tFBTW5Cq5sRoybrsu/UNr0FhySScsoKIZDslIOqa3ka1X66dPQaI+sHsPjnBlKbCo4VvpkJWhbBQqq+0CfLor44WH9zSAByEqr0ZDgV/X8vaPrJhvfZ/GugU1FEXMZbhYXxapSEfTXZ/cIQH9tCFIljzF2ThOci7zlcD/HVyOPBc2fXkmARkHpHnj8NlPxWJNafKa1IlxtK12nmWc= kind_@Mistst�ck"
    "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQDHE0nPj84BoZPCtFj0Kunonv0VSdLLcKCEBosssqJ9jamp+n98RfORy7vE5mPxFrvDA4+yPjNrj+9acCWC48RtRIaTl/FQUEE/c0X0Fqfps5+iQN5eLBk7TxMl4+ylyNq3MZApaHEuj5KmcLojB/F4LJ2o8eV3Z6tkVX4Yzff+t4fBmjbi3BgCIjdJ/TnEoebqtwGXwVxkbRN8aENxQLtoRrAgm+Ci2ZMfYjDVvTufZQdhoq9EY2BZnpckdWsTJ89hvZQW3d0HpbB9Md8SdVOLvRJslRVk7xeBiAc9cztkQHnskC0J3+jgR2L32pvo6rtSmwVu82YaBxv/VLiTn34yRMYRt4DoNiW5gReR34TLf6jGhmtiQzZfNNuVxfszapMwSmTG7DFm1yVeBjdasNkaaU8qNG0y0OvjRe8ioDw1iADMYaIgQMP565AtVieow5G2WM0DUR8+iprAKwzpHjxWhF1lvrwFN1DBRj1u7D0kNAnmyAmsK1iNKzqFmS3LkE8= corvus@corvus-Latitude-5480"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIERG3ps6lWTfTzABZgM/IgzcTU3PhPDH49DlDDYxpthg felix schreiber@FS3001"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIODae0fYEyWHhznGyyyV67XN5ijsiXGO5fVaduAWgIam wagne@JN-Gaiming-PC"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFdBsSa+IhjQP7mYitGRAcFDcat4bXpf00slHw9/4j7C u0_a330@localhost"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINAgMi6v/BoEaIT2k/ScKyc+0I8syZ8q9NCRbKIQOM2t felix@Felix-Home-PC"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIgVtI0yR0OzcA8B7F0ySlAjsFZzvpkgC47yXnJhdThM felix@felixhome"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAc8OcyZeNrp1ZltAZWHPwII2VbLZ7rqfkrlnQRhCzew felix@framedora"
  ] ++ (args.extraPublicKeys or []); # this is used for unit-testing this module and can be removed if not needed

  virtualisation.libvirtd.enable = true;

  system.stateVersion = "24.05";
}
