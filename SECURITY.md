# Security policy

## Supported versions

This repository publishes only the latest release of each app. The build script and the workflows on
`main` are the supported version.

## Reporting a vulnerability

Please do not open a public issue for a security problem.
Report it privately through GitHub instead:
[Report a vulnerability](https://github.com/Icenux/icenux/security/advisories/new).

Include the steps to reproduce and what an attacker could do. Never include real secrets or private keys
in the report.
Reports are answered as soon as possible; once a fix is released, the report is published
as a GitHub security advisory with credit to you unless you prefer otherwise.

## Scope

Reports about the following are especially welcome:

- a package reaching the APT, RPM or pacman repository without a valid signed `SHA256SUMS` of its release,
- a way to make the build publish a package under another app's name or an older version,
- anything that could expose the repository signing key,
- a mismatch between a published key and the fingerprint in `keys/`.

A vulnerability in one of the apps belongs to that app's own repository.
