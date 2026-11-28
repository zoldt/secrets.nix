{
  secrets,
  sops-nix,
  ...
}: {
  flake.modules.nixos.default =
    # sops-nix, decrypting the private .secrets repo's secrets.yaml with the
    # host's age key at activation. Hosts declare the `sops.secrets` their
    # services use.
    {lib, ...}: {
      imports = [sops-nix.nixosModules.sops];

      sops = {
        # Named like a local file so the store path doesn't depend on the input's.
        defaultSopsFile = builtins.path {
          path = "${secrets}/secrets.yaml";
          name = "secrets.yaml";
        };
        age = {
          keyFile = lib.mkDefault "/var/lib/age/key.txt";
          sshKeyPaths = lib.mkDefault [];
        };
        gnupg.sshKeyPaths = lib.mkDefault [];
      };
    };
}
