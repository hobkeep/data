# hobkeep/data

The signed data bundle for [hobkeep](https://github.com/hobkeep/hobkeep): the
model catalog (sources, pinned files and hashes, licences, chat templates)
that hobkeep checks for updates.

> **Test keys.** Until the root key ceremony (a YubiKey, an encrypted key
> file and a paper backup, any 2 of 3), this repository is signed with
> test keys, and hobkeep's binaries do not
> trust it yet: they use their built-in catalog. Do not rely on it.

## How it works

- `main` holds the source: `catalog.json`, and in `root/` every version
  of the TUF root, signed on the maintainer's machine. `keys/` has the
  public keys and the YubiKey's attestation certificates (proof that its
  key was generated on the device). Changes go through pull requests.
- The `sign` workflow, when `catalog.json` or `root/` changes:
  - publishes each new root only if it chains from the published one
    (signed by 2 of the current root keys and 2 of its own);
  - shows the catalog diff in the run summary and **waits for the
    maintainer's approval**, then signs the targets with the targets key
    (the `targets` environment) after hobkeep's strict parser has checked
    the catalog;
  - adds the snapshot and timestamp (the `signing` environment) and
    publishes them into a [TUF](https://theupdateframework.io/)
    repository on the `pages` branch. GitHub Pages serves that branch at
    `https://hobkeep.github.io/data`, which is the only host hobkeep
    contacts for updates.
  It also runs monthly, and re-signs an unchanged catalog when the
  targets expire within 45 days.
- The `refresh` workflow re-signs the timestamp daily with a 7-day
  expiry, so clients can tell a frozen mirror from a quiet catalog. It
  fails loudly when the targets or the root are close to expiring.
- Every published file except the timestamp is immutable. The `pages`
  branch is written only by the workflows, and its history is the audit
  trail of everything signed.
- The root keys never touch CI. Both environments accept only `main`.
  Where each key lives, and the threat model, is in hobkeep's
  [docs/catalog-keys.md](https://github.com/hobkeep/hobkeep/blob/main/docs/catalog-keys.md).

The design, key roles and expiries are in hobkeep's
[docs/signed-catalog.md](https://github.com/hobkeep/hobkeep/blob/main/docs/signed-catalog.md).

## Licence

Apache-2.0. Model licences are listed per model in the catalog.
