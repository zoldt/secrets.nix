{
  description = "Zoldt's secrets wiring, without the secrets";

  outputs = inputs: import ./outputs inputs;

  inputs = {
    flake-parts.url = "github:hercules-ci/flake-parts";
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
    import-tree.url = "github:denful/import-tree";

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Private: the encrypted secrets. `exportIgnore` keeps paths that its
    # .gitattributes marks export-ignore (Magpie's state) out of the store.
    secrets = {
      url = "git+ssh://git@github.com/zoldt/.secrets.git?exportIgnore=1";
      flake = false;
    };
  };
}
