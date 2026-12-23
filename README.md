# Icenux

A shared APT, RPM and pacman (Arch) repository for my applications. It runs on GitHub Pages, no server of its own.
Apps in it so far: [repo-doctor](https://github.com/Icenux/repo-doctor),
[Live-M](https://github.com/Icenux/Live-M), [displays](https://github.com/Icenux/displays),
[scrv](https://github.com/Icenux/scrv), [sound](https://github.com/Icenux/sound), [swaystat](https://github.com/Icenux/swaystat),
[SGC Screensaver](https://github.com/Icenux/arch_SGC_screensaver), the
[HandWritten icon theme](https://github.com/Icenux/hand-written-icons) and the
[HandWritten font](https://github.com/Icenux/hand-written-font).

## How to use it

An app's package adds the Icenux repository on install, so new versions arrive with the regular
system update (`sudo apt update && sudo apt upgrade`, `sudo dnf upgrade`).
Manually (Debian/Ubuntu):

```sh
sudo curl -fsSL https://icenux.github.io/icenux/icenux.asc -o /usr/share/keyrings/icenux.asc
echo 'deb [signed-by=/usr/share/keyrings/icenux.asc] https://icenux.github.io/icenux/apt ./' \
  | sudo tee /etc/apt/sources.list.d/icenux.list
sudo apt update
```

Then install an app with `sudo apt install <package>` (`repo-doctor`, `livem`, `displays`, `scrv`, `sound`,
`swaystat`, `sgc-screensaver`, `hand-written-icon-theme`, `hand-written-fonts`).

Fedora (dnf; so far only `repo-doctor` is published as an RPM):

```sh
sudo tee /etc/yum.repos.d/icenux.repo <<'EOF'
[icenux]
name=Icenux
baseurl=https://icenux.github.io/icenux/rpm
enabled=1
gpgcheck=1
repo_gpgcheck=1
gpgkey=https://icenux.github.io/icenux/icenux.asc
       https://raw.githubusercontent.com/Icenux/icenux/main/keys/repo-doctor.asc
EOF
sudo dnf install repo-doctor
```

dnf shows both fingerprints before it imports the keys; compare them with "Verifying the keys" below. The Icenux key
signs the repository metadata, the package itself is signed with the app's key.

Arch Linux (pacman repository, signed):

```sh
sudo curl -fsSLo /tmp/icenux.asc https://icenux.github.io/icenux/icenux.asc
gpg --show-keys --fingerprint /tmp/icenux.asc   # must be DED1 2904 B5BA E37D 0661 C626 A72C 50E3 F90C D644
sudo pacman-key --add /tmp/icenux.asc
sudo pacman-key --lsign-key DED12904B5BAE37D0661C626A72C50E3F90CD644
sudo tee -a /etc/pacman.conf <<'EOF'
[icenux]
SigLevel = Required
Server = https://icenux.github.io/icenux/arch/$arch
EOF
sudo pacman -Sy livem
```

The fingerprint is also in "Verifying the keys" below. Every package and the database are signed with the Icenux key; a
package still gets in only through the signed `SHA256SUMS` of its release (see below).
Arch packages exist for repo-doctor, livem, displays, scrv, sound, swaystat, sgc-screensaver, hand-written-icon-theme and hand-written-fonts, so for every app in the repository.

## Verifying the keys

Before adding the source, check the fingerprint of the repository key. It is the same on the apps' website
(<https://icenux.github.io/apps/repo-doctor/>) and in the file `keys/fingerprint`, so you have it from two independent places:

```
DED1 2904 B5BA E37D 0661  C626 A72C 50E3 F90C D644
```

```sh
gpg --show-keys --fingerprint /usr/share/keyrings/icenux.asc
```

The releases of each app are signed with the key in `keys/<app>.asc` (`sound`, `swaystat`,
`hand-written-icon-theme` and `hand-written-fonts` share one key, the other apps have their own); you verify the `SHA256SUMS.asc`
of a release like this: `gpg --import keys/<app>.asc && gpg --verify SHA256SUMS.asc SHA256SUMS`.

| App | Signing key fingerprint |
| --- | --- |
| repo-doctor | `61CB 5447 85F6 CE13 3581  65CD DC0A DD39 ACA4 DB9A` |
| livem | `A4F1 F280 4AD3 0A96 4BB9  DA30 2330 7E96 9582 AFD9` |
| displays | `1231 9BE5 B7F6 48ED 8B5D  70E1 2D38 C9DC 9E61 6F6E` |
| scrv | `E0B8 3C1F 064A 94CC 10B9  36DD AF95 4553 54F6 1D8A` |
| sound | `2F08 0A14 8EDF D794 5B12  797E 2560 E766 1934 1805` |
| swaystat | `2F08 0A14 8EDF D794 5B12  797E 2560 E766 1934 1805` |
| sgc-screensaver | `9A97 F6C8 A2EC 7695 9187  4366 B9C5 9E43 05B9 CA8D` |
| hand-written-icon-theme | `2F08 0A14 8EDF D794 5B12  797E 2560 E766 1934 1805` |
| hand-written-fonts | `2F08 0A14 8EDF D794 5B12  797E 2560 E766 1934 1805` |

## How it works

- `apps.txt` – the list of apps (`owner/repository` on GitHub).
- `scripts/build-site.sh` – takes the `.deb`, `.rpm` and `.pkg.tar.zst` from the latest release of each app, verifies the
  signature of `SHA256SUMS` with the key from `keys/` and the checksums of the packages, builds the metadata
  (`Packages`, `Release`, `repodata`, and for Arch `icenux.db` in `arch/x86_64/`) and signs it (APT, RPM and pacman: every Arch package and `icenux.db` get a `.sig`).
- `.github/workflows/publish.yml` – runs the build on a change in `main`, every hour and manually,
  and deploys the result to Pages. On an error (invalid signature, missing package) nothing is deployed
  and the existing repository stays unchanged.
- `scripts/check.sh` and `.github/workflows/check.yml` – checked on every pull request, without the signing key: the scripts
  pass `bash -n` and shellcheck, `apps.txt` is valid and every app has its key and a matching fingerprint in `keys/`.
  Run `scripts/check.sh` locally before opening a pull request.
- The Icenux key signs the repository metadata: the private one is in the `RELEASE_SIGNING_KEY` secret, the public one
  in `keys/icenux.asc` (fingerprint `keys/fingerprint`). An app's release must have `SHA256SUMS` signed
  with the app's key (`keys/<app>.asc` and `keys/<app>.fingerprint`).

The repository always holds only the **latest version** of each app.

## Adding an app

1. The app's release contains `*.deb`, `*.rpm` and/or `*.pkg.tar.zst`, `SHA256SUMS` and `SHA256SUMS.asc` (signed with the app's key).
2. The app's public key goes to `keys/<app>.asc` and its fingerprint to `keys/<app>.fingerprint`.
3. Add a line `owner/repository` to `apps.txt` (and after a space the package name, when it differs from the repository name,
   e.g. `Icenux/Live-M livem`) and open a pull request. Merge it only after the signed release exists, otherwise the build fails
   on the missing release and nothing is deployed.

## Removing an app

1. Delete its line from `apps.txt` and its `keys/<app>.asc` and `keys/<app>.fingerprint` (`scripts/check.sh` reports a key
   without an app), and its entries in this README.
2. After the merge the next build publishes the repository without it. Installed copies stay on users' systems, they just get
   no more updates.

## When publishing fails

Nothing is deployed and users keep the last working repository, but no app gets updates until it is fixed.
The reason is in the log of the failed **Publish** run (Actions tab, or `gh run view <id> --log-failed`), on a line starting
with `build-site:` (the messages are in Czech):

| Message | Cause and fix |
| --- | --- |
| `neplatný podpis SHA256SUMS`, `není podepsaný klíčem …` | The release is signed with another key than `keys/<app>.asc`. Sign it again with the right key, or check why the key changed before you replace it here. |
| `kontrolní součet balíčku nesedí` | A package was changed after `SHA256SUMS` was made. Do not work around it; find out why and publish a new release. |
| `verze neodpovídá značce …`, `balíček není '…'` | The version or the name inside the package differs from the release tag or from `apps.txt`. |
| `chybí keys/…` | The app's key or fingerprint file is missing. |
| `neuvádí .deb, .rpm ani .pkg.tar.zst` | `SHA256SUMS` of the latest release lists no package. |

An error without `build-site:` from `gh release` usually means that the latest release or its `SHA256SUMS(.asc)` does not
exist. After the fix run the **Publish** workflow by hand (`gh workflow run publish.yml`) or wait for the hourly run.

## Replacing the Icenux key

The key has no expiry date, so it is replaced only when it leaks or is lost. GitHub never shows a stored secret again,
so `RELEASE_SIGNING_KEY` is not a backup.

1. Create a new key and store the private part in the `RELEASE_SIGNING_KEY` secret.
2. In one pull request change `keys/icenux.asc`, `keys/fingerprint` and the fingerprints in this README; change the
   fingerprint on the apps' website too (`_data/keys.yml` in `Icenux/icenux.github.io`).
3. Release new versions of the apps whose packages carry the Icenux key.
4. Tell the users: once the repository is signed with the new key, systems that know only the old one refuse it, updates
   included. They have to add the new key by hand as in "How to use it", after checking its fingerprint.

If the key leaked, also revoke the old one and say so publicly, as anyone who has it can sign a repository in the name of Icenux.

## Contributing changes

`main` is protected: changes go in through a pull request, the `check` run has to pass and every commit must be signed.
Before the first commit run `pre-commit install`; it adds the checks from `.pre-commit-config.yaml` to every commit and push.

## Scheduled runs

GitHub disables scheduled workflows after 60 days without activity in the repository. If the hourly run
stops, just re-enable it in the Actions tab or run it manually.
