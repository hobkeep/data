# hobkeep/data

The signed data bundle for [hobkeep](https://github.com/hobkeep/hobkeep): the
model catalog (sources, pinned files and hashes, licences, chat templates)
that hobkeep checks for updates.

> **Test keys.** Until the root key ceremony (two hardware keys, 2 of 2),
> this repository is signed with test keys, and hobkeep's binaries do not
> trust it yet: they use their built-in catalog. Do not rely on it.

## How it works

- `main` holds the source, `catalog.json`, and in `signed/` the catalog
  as signed offline by the targets key, together with its
  `targets.json`. Changes go through pull requests. hobkeep's strict parser
  checks the catalog both when it is signed and when it is published.
- The `publish` workflow checks the signed targets against the published
  root (signature, next version, expiry, catalog hash), then adds the
  snapshot and timestamp and publishes them into a
  [TUF](https://theupdateframework.io/) repository on the `pages` branch.
  GitHub Pages serves that branch at `https://hobkeep.github.io/data`,
  which is the only host hobkeep contacts for updates:
  - `metadata/N.root.json` and `metadata/timestamp.json`, plus
    `N.targets.json` and `N.snapshot.json`;
  - `targets/<sha256>.catalog.json`.
- Every file except the timestamp is immutable once written. The timestamp
  is re-signed daily with a 7-day expiry, so clients can tell a frozen
  mirror from a quiet catalog.
- The `pages` branch is written only by the workflow. Its history is the
  audit trail of everything signed.
- The root and targets keys never touch CI. They are signed offline (see
  hobkeep's
  [docs/offline-signing.md](https://github.com/hobkeep/hobkeep/blob/main/docs/offline-signing.md)).
  Only the snapshot and timestamp keys are online, as secrets of the
  `signing` environment, which only `main` can use.

The design, key roles and expiries are in hobkeep's
[docs/signed-catalog.md](https://github.com/hobkeep/hobkeep/blob/main/docs/signed-catalog.md).

## Licence

Apache-2.0. Model licences are listed per model in the catalog.
