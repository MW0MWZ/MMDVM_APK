# Ham Radio APK Repository

Alpine Linux package repository for Ham Radio software, hosted on GitHub Pages.

[![Build Status](https://github.com/MW0MWZ/MMDVM_APK/actions/workflows/build-packages.yml/badge.svg)](https://github.com/MW0MWZ/MMDVM_APK/actions)

## 🌐 Repository URL

- **Web**: https://apk.pistar.uk
- **Repository**: https://apk.pistar.uk/v{version}/community

## 📦 Available Packages

### Core MMDVM Software

| Package | Description | Components | Upstream |
|---------|-------------|------------|----------|
| **mmdvmhost** | MMDVM host, display driver, info service & calibration tool | MMDVM-Host, MMDVM-Display, NextionUpdater, MMDVM-Info, MMDVMCal | [MMDVM-Host](https://github.com/g4klx/MMDVM-Host), [MMDVM-Display](https://github.com/g4klx/MMDVM-Display), [MMDVM-Info](https://github.com/g4klx/MMDVM-Info) & [MMDVMCal](https://github.com/g4klx/MMDVMCal) |

### Repeater Software

| Package | Description | Components | Upstream |
|---------|-------------|------------|----------|
| **dstarrepeater** | D-Star Repeater Controller | dstarrepeaterd | [DStarRepeater](https://github.com/g4klx/DStarRepeater) |

### Gateway & Client Packages

| Package | Description | Components | Upstream |
|---------|-------------|------------|----------|
| **dmrclients** | DMR Gateway and Cross-Mode converters | DMRGateway, DMR2YSF, DMR2NXDN | [DMRGateway](https://github.com/g4klx/DMRGateway) & [MMDVM_CM](https://github.com/nostar/MMDVM_CM) |
| **dstarclients** | D-Star Gateway and tools | DStarGateway, dgwremotecontrol, dgwtexttransmit, dgwtimeserver, dgwvoicetransmit | [DStarGateway](https://github.com/g4klx/DStarGateway) |
| **ysfclients** | YSF Gateway, Parrot, DGId Gateway and Cross-Mode converters | YSFGateway, YSFParrot, DGIdGateway, YSF2DMR, YSF2NXDN, YSF2P25 | [YSFClients](https://github.com/g4klx/YSFClients) & [MMDVM_CM](https://github.com/nostar/MMDVM_CM) |
| **nxdnclients** | NXDN Gateway, Parrot and Cross-Mode converter | NXDNGateway, NXDNParrot, NXDN2DMR | [NXDNClients](https://github.com/g4klx/NXDNClients) & [MMDVM_CM](https://github.com/nostar/MMDVM_CM) |
| **p25clients** | P25 Gateway and Parrot | P25Gateway, P25Parrot | [P25Clients](https://github.com/g4klx/P25Clients) |
| **pocsagclients** | POCSAG/DAPNET Gateway for paging | DAPNETGateway | [DAPNETGateway](https://github.com/g4klx/DAPNETGateway) |
| **fmclients** | FM Gateway for analog-to-digital bridging | FMGateway | [FMGateway](https://github.com/g4klx/FMGateway) |
| **aprsclients** | APRS Gateway between APRS-IS and RF | APRSGateway | [APRSGateway](https://github.com/g4klx/APRSGateway) |

## 🏔️ Supported Alpine Linux Versions

- Alpine 3.24 (latest)
- Alpine 3.23 (also the pi-star package)

## 🖥️ Supported Architectures

- `x86_64` - 64-bit Intel/AMD
- `armhf` - 32-bit ARM (armv6, includes Raspberry Pi GPIO support)
- `aarch64` - 64-bit ARM (includes Raspberry Pi GPIO support)

## 🚀 Quick Start

### Installation

Add the repository and install packages on your Alpine Linux system:

```bash
# Add repository (replace 3.23 with your Alpine version)
echo "https://apk.pistar.uk/v3.23/community" >> /etc/apk/repositories

# Add public key
wget -O /etc/apk/keys/hamradio.rsa.pub https://apk.pistar.uk/hamradio.rsa.pub

# Update and install
apk update

# Install all packages
apk add mmdvmhost aprsclients dmrclients dstarclients dstarrepeater \
        fmclients nxdnclients p25clients pocsagclients ysfclients

# Or install specific packages
apk add mmdvmhost          # MMDVM Host only
apk add dstarrepeater      # D-Star Repeater Controller
apk add dstarclients       # D-Star Gateway clients
```

### Starting Services

All packages include OpenRC init scripts with logical service names:

```bash
# Configure services: templates ship in /usr/share/<package>/, live
# configuration goes in /etc/<package>/. The mmdvmhost package creates
# its configs from the templates on install.
cp /usr/share/dmrclients/DMRGateway.ini.example /etc/dmrclients/DMRGateway.ini
cp /usr/share/ysfclients/YSFGateway.ini.example /etc/ysfclients/YSFGateway.ini
cp /usr/share/dstarrepeater/dstarrepeater.ini.example /etc/dstarrepeater/dstarrepeater.ini

# Start services
rc-service mmdvmhost start      # MMDVM-Host
rc-service displaydriver start  # MMDVM-Display
rc-service mmdvminfo start      # MMDVM-Info (used by MMDVM-Display)
rc-service dmrgateway start     # DMR Gateway
rc-service ysfgateway start     # YSF Gateway + Parrot
rc-service dgidgateway start    # DGId Gateway
rc-service nxdngateway start    # NXDN Gateway + Parrot
rc-service p25gateway start     # P25 Gateway + Parrot
rc-service dstargateway start   # D-Star Gateway
rc-service dstarrepeater start  # D-Star Repeater Controller

# Cross-mode converters
rc-service ysf2dmr start        # YSF to DMR
rc-service ysf2nxdn start       # YSF to NXDN
rc-service ysf2p25 start        # YSF to P25
rc-service dmr2ysf start        # DMR to YSF
rc-service dmr2nxdn start       # DMR to NXDN
rc-service nxdn2dmr start       # NXDN to DMR

# Enable at boot
rc-update add mmdvmhost default
rc-update add dmrgateway default
rc-update add dstarrepeater default
```

## 🔧 Building Packages

Packages are built using GitHub Actions. To trigger a build:

1. Go to [Actions](https://github.com/MW0MWZ/MMDVM_APK/actions)
2. Select "Build APK Packages" workflow
3. Click "Run workflow"
4. Select options:
   - **Package**: Choose specific package or "all"
   - **Alpine Version**: Choose specific version or "all"
5. Click "Run workflow"

The build process:
- Clones source from upstream git repositories
- Builds for all architectures using QEMU emulation
- Signs packages with repository private key
- Keeps the newest 5 versions of each package (by version number) and removes older ones
- Generates repository indexes
- Deploys to GitHub Pages

Both this workflow and "Build Pi-Star APK" publish through `scripts/publish-repo.sh`. Every publish adds its packages to gh-pages as it is at that moment, then tidies the whole repository (keeps the newest 5 versions of every package, removes stale or leftover indexes, signs a fresh index for every folder, restores the key and site files, rewrites STATS.md and README.md) and pushes without force, starting again if another workflow pushed first, so neither can undo the other's release.

Every workflow ends by deleting old workflow runs (`cleanup-runs.yml`, also weekly): successful runs older than 5 days, others older than 30 days.

### Automatic Builds

The repository monitors upstream repositories for changes and automatically rebuilds packages when updates are detected.

Each package builds on its own: one that fails to build on any architecture or Alpine version is left out of the publish, the others are still published, and the run is marked failed.

`build-state.txt` on gh-pages records, for every package, the upstream commits it was last published from, and how many automatic builds the update check has started for its current commits. A package whose current commits were never published (its build failed or was cancelled) is built again by the next update check, while no build is queued or running. Each set of commits gets at most 2 automatic builds, so a package that keeps failing stops being retried: it builds again when upstream moves on, or when built by hand. A manual build that publishes it clears the count.

## 📝 Package Versioning

Packages use date-based versioning with git commit tracking:
- Format: `YYYY.MM.DD-r0`
- Example: `2025.01.01-r0`
- Git commit hash is embedded in the package metadata

## 🔑 Repository Signing

All packages and indexes are signed with RSA keys:
- **Public Key**: https://apk.pistar.uk/hamradio.rsa.pub
- **Private Key**: Stored securely in GitHub Secrets

## 🛠️ Development

### Repository Structure

```
MMDVM_APK/
├── .github/workflows/   # GitHub Actions workflows
│   └── build-packages.yml
├── packages/community/  # Package definitions
│   ├── mmdvmhost/       # MMDVM-Host, MMDVM-Display, MMDVM-Info, MMDVMCal
│   ├── dstarrepeater/   # D-Star Repeater Controller
│   ├── dmrclients/      # DMRGateway, DMR2YSF, DMR2NXDN
│   ├── dstarclients/    # DStarGateway and tools
│   ├── ysfclients/      # YSFGateway, YSFParrot, DGIdGateway, YSF2*
│   ├── nxdnclients/     # NXDNGateway, NXDNParrot, NXDN2DMR
│   ├── p25clients/      # P25Gateway, P25Parrot
│   ├── pocsagclients/   # DAPNETGateway
│   ├── fmclients/       # FMGateway
│   └── aprsclients/     # APRSGateway
│       ├── APKBUILD     # Build recipe
│       ├── *.initd      # OpenRC init scripts
│       └── *.confd      # Configuration defaults
├── keys/                # Public keys (private keys in GitHub Secrets)
├── scripts/             # Build and maintenance scripts
├── docs/                # Documentation
└── index.html           # Repository landing page
```

### File Layout

Packages never ship files in `/etc/<package>/` — they create the directory empty. Package-owned files live under `/usr`:

| Path | Contents |
|------|----------|
| `/usr/bin/` | Binaries (e.g. `MMDVM-Host`, `MMDVM-Display`, `MMDVM-Info`) |
| `/usr/share/<package>/*.ini.example` | Configuration templates, replaced on every upgrade |
| `/usr/share/<package>/` | Default data (RSSI maps, audio, host list snapshots) |
| `/etc/<package>/` | Live configuration and downloaded host files — yours, never overwritten |

This keeps upgrades from touching user configuration, and lets Pi-Star OS persist `/etc/<package>/` across A/B slot upgrades without hiding newer templates.

Upstream renamed MMDVMHost to MMDVM-Host and Display-Driver to MMDVM-Display in May 2026. On install or upgrade, the `mmdvmhost` package renames `/etc/mmdvmhost/MMDVMHost.ini` (or `MMDVM.ini`) to `MMDVM-Host.ini` and `DisplayDriver.ini` to `MMDVM-Display.ini`. The OpenRC service names (`mmdvmhost`, `displaydriver`) are unchanged.

### Package Organization

The repository follows a logical grouping structure:

- **Protocol-specific clients**: `dmrclients`, `dstarclients`, `ysfclients`, `nxdnclients`, `p25clients`
  - Each contains the main gateway, parrot/test tools, and cross-mode converters where applicable
- **Repeater controllers**: `dstarrepeater` - Complete D-Star repeater system
- **Core software**: `mmdvmhost` - MMDVM-Host, MMDVM-Display, MMDVM-Info and MMDVMCal
- **Single-purpose clients**: `aprsclients`, `pocsagclients`, `fmclients`

### Adding New Packages

1. Create package directory: `packages/community/{package_name}/`
2. Add APKBUILD file with build instructions
3. Add OpenRC init scripts and configuration files
4. Test locally with Docker (optional)
5. Commit and run workflow

See [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) for detailed instructions.

### Local Testing

Test builds locally using Docker:

```bash
# Clone repository
git clone https://github.com/MW0MWZ/MMDVM_APK.git
cd MMDVM_APK

# Test build (requires Docker)
./scripts/build-package.sh mmdvmhost x86_64 3.23
./scripts/build-package.sh dmrclients x86_64 3.23
./scripts/build-package.sh dstarrepeater x86_64 3.23
```

## 📚 Documentation

- [Building Packages](docs/BUILDING.md) - Detailed build process
- [APK Signing](docs/SIGNING.md) - Package signing details
- [Contributing](docs/CONTRIBUTING.md) - How to contribute

## 🤝 Contributing

Contributions are welcome! Please:
1. Fork the repository
2. Create a feature branch
3. Add your package following the guidelines
4. Submit a pull request

All packages must be Ham Radio related and build from source.

## 📜 License

- Repository infrastructure: MIT License
- Individual packages maintain their upstream licenses
- All packages: GPL-2.0-or-later

## 👤 Maintainer

**MW0MWZ** - andy@mw0mwz.co.uk

## 🔗 Links

- **Repository**: https://github.com/MW0MWZ/MMDVM_APK
- **Issues**: https://github.com/MW0MWZ/MMDVM_APK/issues
- **Web Interface**: https://apk.pistar.uk
- **Sister DEB Repository**: https://deb.pistar.uk

---

Built with ❤️ for the Amateur Radio community by Andy Taylor (MW0MWZ)
