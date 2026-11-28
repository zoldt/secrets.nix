# secrets.nix

How Zoldt's hosts get their secrets. The encrypted secrets themselves live in a
separate, private repository.

Import `modules.nixos.default` for sops-nix, decrypting `secrets.yaml` from the
private `.secrets` repo (a non-flake input) with the age key at
`/var/lib/age/key.txt`. Then declare `sops.secrets` in the modules that use them.
Evaluating it needs read access to `.secrets`.
