# ijija releases

ijija is a code review CLI. It turns a pull request, a branch or your uncommitted work into a reading plan: related changes grouped, in an order where each group builds on the last, each with a risk tier and the reasons for it. It runs on your machine.

**Site:** https://zabilal-odoba.github.io/ijija-releases/

This repository holds ijija's release binaries, install scripts and website. ijija itself is proprietary and its source is not public. It is free to use during the beta under [TERMS.md](TERMS.md).

## Install

macOS and Linux:

```sh
curl -fsSL https://zabilal-odoba.github.io/ijija-releases/install.sh | sh
```

Windows (PowerShell):

```powershell
irm https://zabilal-odoba.github.io/ijija-releases/install.ps1 | iex
```

The scripts download the archive for your system from the [latest release](https://github.com/zabilal-odoba/ijija-releases/releases/latest), check it against the release's `checksums.txt`, and install `ijija` without sudo or admin rights. Set `IJIJA_VERSION=0.1.0` to pin a version and `IJIJA_INSTALL_DIR` to choose the folder.

To check a download by hand, verify the checksums file's Sigstore signature and then the archive:

```sh
cosign verify-blob checksums.txt --signature checksums.txt.sig --certificate checksums.txt.pem \
  --certificate-identity-regexp '^https://github.com/zabilal-odoba/ijija/' \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com
sha256sum --ignore-missing -c checksums.txt
```

Then run `ijija doctor` to check your setup.

## Privacy

ijija has no servers. [PRIVACY.md](PRIVACY.md) lists every network destination its code can contact, and [TELEMETRY.md](TELEMETRY.md) describes the usage events it sends only if you agree.

## Problems

Run `ijija bug` to collect a report, then [open an issue](https://github.com/zabilal-odoba/ijija-releases/issues).
