# secrets.nix

How Zoldt's hosts get their secrets. The encrypted secrets themselves live in a
separate, private repository.

Import `modules.nixos.default` for sops-nix with the age key at
`/var/lib/age/key.txt`, and pass it the encrypted file:

```nix
zoldt.secrets.sopsFile = "${secrets}/secrets.yaml";
```

Then declare `sops.secrets` in the modules that use them.

Import `modules.homeManager.default` for the `sops` CLI. To have it fetch its age
key from a password manager instead of a key file, set
`zoldt.secrets.ageKeyCommand`, e.g. `"rbw get age-master"`.
