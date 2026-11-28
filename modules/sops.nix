{sops-nix, ...}: {
  flake.modules.nixos.default =
    # sops-nix, decrypting the caller's sops file with the host's age key at
    # activation. Hosts set `zoldt.secrets.sopsFile` and declare the
    # `sops.secrets` their services use.
    {
      config,
      lib,
      ...
    }: {
      imports = [sops-nix.nixosModules.sops];

      options.zoldt.secrets.sopsFile = lib.mkOption {
        type = lib.types.path;
        description = "The sops-encrypted file to decrypt, such as a private repo's secrets.yaml.";
      };

      config.sops = {
        # Stored under its own name, so the store path depends only on the file.
        defaultSopsFile = builtins.path {
          path = config.zoldt.secrets.sopsFile;
          name = baseNameOf config.zoldt.secrets.sopsFile;
        };
        age = {
          keyFile = lib.mkDefault "/var/lib/age/key.txt";
          sshKeyPaths = lib.mkDefault [];
        };
        gnupg.sshKeyPaths = lib.mkDefault [];
      };
    };
}
