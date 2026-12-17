# Install ijija on Windows (spec INS-02).
#
#   irm https://zabilal-odoba.github.io/ijija-releases/install.ps1 | iex
#
# $env:IJIJA_VERSION      a version to install (default: the latest release)
# $env:IJIJA_INSTALL_DIR  where to put ijija.exe (default: %LOCALAPPDATA%\ijija\bin)
#
# The archive is checked against the release's checksums.txt before
# anything is installed. Nothing needs administrator rights.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

function Install-Ijija {
    $Name = 'ijija'
    $Repo = if ($env:IJIJA_RELEASES_REPO) { $env:IJIJA_RELEASES_REPO } else { 'zabilal-odoba/ijija-releases' }
    $Base = if ($env:IJIJA_DOWNLOAD_BASE) { $env:IJIJA_DOWNLOAD_BASE } else { "https://github.com/$Repo/releases" }

    $osArch = $null
    try { $osArch = [System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString() } catch { }
    if (-not $osArch) {
        $osArch = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }
    }
    switch -Regex ($osArch) {
        '^(X64|AMD64)$' { $arch = 'amd64' }
        '^(Arm64|ARM64)$' { $arch = 'arm64' }
        default { throw "$Name install: $osArch is not supported; see $Base" }
    }

    $version = if ($env:IJIJA_VERSION) { $env:IJIJA_VERSION } else { 'latest' }
    if ($version -eq 'latest') {
        $url = "$Base/latest/download"
    } elseif ($version -match '^v?\d+\.\d+\.\d+') {
        if (-not $version.StartsWith('v')) { $version = "v$version" }
        $url = "$Base/download/$version"
    } else {
        throw "$Name install: IJIJA_VERSION=$version is not a version like 1.2.3"
    }

    $archive = "${Name}_windows_$arch.zip"
    $dir = if ($env:IJIJA_INSTALL_DIR) { $env:IJIJA_INSTALL_DIR } else { Join-Path $env:LOCALAPPDATA "$Name\bin" }

    $tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("$Name-" + [System.Guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $tmp | Out-Null
    try {
        Write-Host "Downloading $Name ($version, windows/$arch)..."
        Invoke-WebRequest -UseBasicParsing -Uri "$url/$archive" -OutFile (Join-Path $tmp $archive)
        Invoke-WebRequest -UseBasicParsing -Uri "$url/checksums.txt" -OutFile (Join-Path $tmp 'checksums.txt')

        $want = $null
        foreach ($line in Get-Content (Join-Path $tmp 'checksums.txt')) {
            $f = $line -split '\s+'
            if ($f.Count -ge 2 -and ($f[1] -eq $archive -or $f[1] -eq "*$archive")) { $want = $f[0].ToLower(); break }
        }
        if (-not $want) { throw "$Name install: checksums.txt does not list $archive" }
        $got = (Get-FileHash -Algorithm SHA256 (Join-Path $tmp $archive)).Hash.ToLower()
        if ($got -ne $want) { throw "$Name install: checksum mismatch for $archive (want $want, got $got); nothing was installed" }

        $x = Join-Path $tmp 'x'
        Expand-Archive -Path (Join-Path $tmp $archive) -DestinationPath $x
        $exe = Join-Path $x "$Name.exe"
        if (-not (Test-Path $exe)) { throw "$Name install: $archive does not contain $Name.exe" }

        New-Item -ItemType Directory -Force -Path $dir | Out-Null
        $dest = Join-Path $dir "$Name.exe"
        # A running ijija.exe cannot be overwritten but can be renamed.
        if (Test-Path $dest) {
            $old = "$dest.old"
            Remove-Item -Force $old -ErrorAction SilentlyContinue
            Rename-Item -Path $dest -NewName (Split-Path $old -Leaf)
        }
        Copy-Item $exe $dest
        Write-Host "Installed $Name to $dest"

        $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
        $parts = @()
        if ($userPath) { $parts = $userPath -split ';' | Where-Object { $_ } }
        if ($parts -notcontains $dir) {
            if ($env:IJIJA_NO_PATH_UPDATE) {
                Write-Host "$dir is not on your PATH; add it in Settings > Environment variables."
            } else {
                [Environment]::SetEnvironmentVariable('Path', (($parts + $dir) -join ';'), 'User')
                $env:Path = "$env:Path;$dir"
                Write-Host "Added $dir to your user PATH. Open a new terminal to use it everywhere."
            }
        }
        Write-Host ""
        Write-Host "Next: run '$Name doctor' to check git, your forge login and AI setup."
    } finally {
        Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
    }
}

Install-Ijija
