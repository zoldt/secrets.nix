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
        # Stored on its own under its file name, so the store path depends only on
        # the file. A name can't refer to a store path, hence dropping the context.
        defaultSopsFile = builtins.path {
          path = config.zoldt.secrets.sopsFile;
          name = builtins.unsafeDiscardStringContext (baseNameOf config.zoldt.secrets.sopsFile);
        };
        age = {
          keyFile = lib.mkDefault "/var/lib/age/key.txt";
          sshKeyPaths = lib.mkDefault [];
        };
        gnupg.sshKeyPaths = lib.mkDefault [];
      };
    };

  flake.modules.homeManager.default =
    # The sops CLI, for editing encrypted files. Set `zoldt.secrets.ageKeyCommand`
    # and sops gets its age key from that command (SOPS_AGE_KEY_CMD), so no key
    # file sits on disk.
    {
      config,
      lib,
      pkgs,
      ...
    }: {
      options.zoldt.secrets.ageKeyCommand = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "rbw get age-master";
        description = "Command that prints an age secret key for sops to use.";
      };

      config = {
        home.packages = [pkgs.sops];
        home.sessionVariables = lib.mkIf (config.zoldt.secrets.ageKeyCommand != null) {
          SOPS_AGE_KEY_CMD = config.zoldt.secrets.ageKeyCommand;
        };
      };
    };
}
