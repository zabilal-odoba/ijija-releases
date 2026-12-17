#!/bin/sh
# Install ijija on macOS or Linux (spec INS-01).
#
#   curl -fsSL https://zabilal-odoba.github.io/ijija-releases/install.sh | sh
#
# IJIJA_VERSION      a version to install (default: the latest release)
# IJIJA_INSTALL_DIR  where to put the binary (default: ~/.local/bin)
#
# The archive is checked against the release's checksums.txt before
# anything is installed. Nothing needs sudo.
set -eu

NAME=ijija
REPO="${IJIJA_RELEASES_REPO:-zabilal-odoba/ijija-releases}"
BASE="${IJIJA_DOWNLOAD_BASE:-https://github.com/$REPO/releases}"

say() { printf '%s\n' "$*"; }
die() { printf '%s: %s\n' "$NAME install" "$*" >&2; exit 1; }

# The OS and CPU.
case "$(uname -s)" in
Darwin) os=darwin ;;
Linux) os=linux ;;
MINGW* | MSYS* | CYGWIN*) die "on Windows, run in PowerShell: irm https://zabilal-odoba.github.io/ijija-releases/install.ps1 | iex" ;;
*) die "$(uname -s) is not supported; see $BASE" ;;
esac
case "$(uname -m)" in
x86_64 | amd64) arch=amd64 ;;
arm64 | aarch64) arch=arm64 ;;
*) die "$(uname -m) is not supported; see $BASE" ;;
esac
# A shell under Rosetta reports x86_64 on an Apple silicon Mac.
if [ "$os" = darwin ] && [ "$arch" = amd64 ] && [ "$(sysctl -n sysctl.proc_translated 2>/dev/null || echo 0)" = 1 ]; then
	arch=arm64
fi

# The version.
version="${IJIJA_VERSION:-latest}"
case "$version" in
latest) url="$BASE/latest/download" ;;
v[0-9]*.[0-9]*.[0-9]*) url="$BASE/download/$version" ;;
[0-9]*.[0-9]*.[0-9]*) version="v$version"; url="$BASE/download/$version" ;;
*) die "IJIJA_VERSION=$version is not a version like 1.2.3" ;;
esac

archive="${NAME}_${os}_${arch}.tar.gz"
dir="${IJIJA_INSTALL_DIR:-$HOME/.local/bin}"

if command -v curl >/dev/null 2>&1; then
	fetch() { curl -fsSL --proto '=https,http' --retry 2 -o "$2" "$1"; }
elif command -v wget >/dev/null 2>&1; then
	fetch() { wget -q -O "$2" "$1"; }
else
	die "curl or wget is needed"
fi
if command -v sha256sum >/dev/null 2>&1; then
	sha() { sha256sum "$1" | cut -d ' ' -f 1; }
elif command -v shasum >/dev/null 2>&1; then
	sha() { shasum -a 256 "$1" | cut -d ' ' -f 1; }
else
	die "sha256sum or shasum is needed to check the download"
fi

tmp="$(mktemp -d 2>/dev/null || mktemp -d -t "$NAME")"
trap 'rm -rf "$tmp"' EXIT INT TERM

say "Downloading $NAME ($version, $os/$arch)…"
fetch "$url/$archive" "$tmp/$archive" || die "could not download $url/$archive"
fetch "$url/checksums.txt" "$tmp/checksums.txt" || die "could not download $url/checksums.txt"

want="$(awk -v f="$archive" '$2 == f || $2 == "*" f { print $1; exit }' "$tmp/checksums.txt")"
[ -n "$want" ] || die "checksums.txt does not list $archive"
got="$(sha "$tmp/$archive")"
[ "$got" = "$want" ] || die "checksum mismatch for $archive (want $want, got $got); nothing was installed"

mkdir -p "$tmp/x"
tar -xzf "$tmp/$archive" -C "$tmp/x" || die "could not unpack $archive"
[ -f "$tmp/x/$NAME" ] || die "$archive does not contain $NAME"

mkdir -p "$dir" || die "cannot create $dir; set IJIJA_INSTALL_DIR to a folder you can write"
# Replace, never write into, a running binary.
cp "$tmp/x/$NAME" "$dir/.$NAME.new" && chmod 755 "$dir/.$NAME.new" && mv -f "$dir/.$NAME.new" "$dir/$NAME" ||
	die "cannot write to $dir; set IJIJA_INSTALL_DIR to a folder you can write"
say "Installed $NAME to $dir/$NAME"

# PATH: print the exact line for the user's shell.
case ":$PATH:" in
*":$dir:"*) ;;
*)
	say ""
	say "$dir is not on your PATH. Add it:"
	case "$(basename "${SHELL:-sh}")" in
	zsh) say "  echo 'export PATH=\"$dir:\$PATH\"' >> ~/.zshrc && exec zsh" ;;
	bash)
		rc=~/.bashrc
		[ "$os" = darwin ] && rc=~/.bash_profile
		say "  echo 'export PATH=\"$dir:\$PATH\"' >> $rc && exec bash"
		;;
	fish) say "  fish_add_path $dir" ;;
	*) say "  export PATH=\"$dir:\$PATH\"   (in your shell's startup file)" ;;
	esac
	;;
esac

say ""
say "Next: run '$NAME doctor' to check git, your forge login and AI setup."
