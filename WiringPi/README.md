# Vendored wiringPi board libraries

Pi-Star needs a wiringPi for each non-Raspberry-Pi board, and each board has its
own fork, on somebody else's account:

| Directory  | Board            | Upstream                                      | Vendored from | Last upstream commit |
|------------|------------------|-----------------------------------------------|---------------|----------------------|
| `nanopi/`  | NanoPi Neo       | `friendlyarm/WiringNP`                        | `3e6817c`     | 2021-04-25           |
| `orangepi/`| Orange Pi Zero   | `orangepi-xunlong/wiringOP`                   | `0bb8611`     | 2026-11-12           |
| `odroid/`  | Odroid XU3/XU4   | `hardkernel/wiringPi`                         | `df44ee6`     | 2026-08-19           |

The source is kept here rather than cloned at build time. Three third-party
repositories, none of them ours, each needing local fixes before it builds or
works at all on a mainline kernel, is three ways for the whole package set to
stop building for reasons outside this project. WiringNP has not moved since
April 2021, and none of these forks is going anywhere useful: the boards are
fixed hardware and the pin maps are finished.

Keeping the source also fixes a subtler problem. The build pipeline rewrites
`_gitcommit` in a copied APKBUILD with the fork's current `HEAD` before
building, so a commit pinned in the APKBUILD never actually pinned anything, and
a patch could stop applying without a single change on our side.

## These trees are already patched

Each tree is its upstream commit **with every source fix applied**. The build
applies nothing: `prepare()` copies the tree and then asserts the fixes are
present, so a directory replaced with a pristine clone fails the build rather
than silently producing a package that misbehaves on hardware.

What differs from upstream is recorded, per board, in `pistar-changes/`. Those
diffs are the audit trail; they are not applied by anything.

- **All three** — `gpio i2cdetect` now takes an optional port, validates one it
  is given, rejects a bus that does not exist, and otherwise falls back to the
  lowest bus that does, naming the others without scanning them. Previously the
  Odroid's ignored the argument and scanned a bus mainline does not create, the
  NanoPi's ignored it too, and the Orange Pi's demanded one and parsed it with
  `atoi`, so a non-numeric argument scanned bus 0 and reported success.
- **nanopi** — `waitForInterrupt()` returned with no value on one path, which
  GCC 14 rejects outright; `digitalReadSilence()` and `getAltSilence()` were
  defined and exported but never declared, so `gpio` stopped linking; and board
  detection read `/sys/class/sunxi_info/sys_info`, a FriendlyARM BSP file that
  mainline does not provide, so every call reported "Is not NanoPi based board".
  The board ID is now derived from the device tree when that file is absent.
- **orangepi** — board detection read `/etc/orangepi-release` or
  `/etc/armbian-release`, neither of which exists on Alpine, so every entry
  point reported "Unable to determine board revision". The `BOARD=` value is now
  derived from the device tree when neither file is there. A release file still
  wins when present, so an Armbian host is unaffected.
- **nanopi** — `softPwmCreate()` validated the wrong thing: the guard read
  `if (range <= 0)` where the argument is `pwmRange`, so it compared the static
  `range[]` array's address with zero and could never fire. A caller passing a
  range of zero or less got through and set `range[pin] = 0`, which then defeats
  both the "already running on this pin" guard and `softPwmStop()`. Both other
  forks already test `pwmRange` here, which is what shows this was a slip.
- **orangepi** — two `regval = regval = readR(...)` double assignments in the
  RK3588 and RK3566 clock paths, which modify the same object twice with no
  sequence point between, and four `char *`/`uint8_t *` signedness mismatches in
  `oled.c` and `w25q64.c`.
- **nanopi, odroid** — `calloc(sizeof(x), 1)` had its arguments transposed, and
  four `if (p = strtok(...))` assignments in board detection were
  unparenthesised, which makes a deliberate assignment unreadable from a
  mistyped `==`.
- **All three** — upstream's own `.gitignore` files were removed. They exist to
  hide upstream's build output, they have no effect on a build, and two of them
  matched files upstream tracked anyway (`*.in`, `debian-template/wiringPi`),
  which would have dropped those files from this repository silently.

Those came out of compiling all three with `-Wall -Wextra -O2` in the same
Alpine armhf container the packages are built in. What is deliberately **not**
fixed is the cosmetic remainder: unused parameters, variables and functions,
nearly all of them in Rockchip code paths or the `w25q64` SPI-flash driver that
no Pi-Star board reaches, and two `-Wmissing-braces` in `font.h` where the flat
initialiser is valid C with correct semantics and bracing it would rewrite
hundreds of lines of font data. The `rc set but not used` run in `w25q64.c`
discards SPI transfer results, which is an error-handling design question in
that driver rather than a warning to silence.

## Versions, and why there is no longer a shared one

Each tree publishes its own version: **nanopi 2.20**, **orangepi 2.58**,
**odroid 3.17.1**. Nothing is read from upstream WiringPi any more, and nothing
is generated at build time.

It used to be. Each package cloned upstream WiringPi, read its `VERSION`, and
stamped that number - 3.20 - onto the fork, rewriting `version.h`, the `gpio.c`
`VERSION` define and the NanoPi's Makefile link lines to match. That existed for
one reason: MMDVM-Display is built once for armhf and shared across every image,
and it was linked against `libwiringPi.so.3.20`, so a library offering any other
soname could not satisfy it.

The libraries now carry an **unversioned soname**, `libwiringPi.so`. The linker
records a library's `DT_SONAME`, not the filename it opened, so every consumer
built against any of them records `libwiringPi.so` and apk asks for
`so:libwiringPi.so` - which all four wiringPi packages provide, this project's
three and the Raspberry Pi one. The version number stops being load-bearing, so
each fork is free to state the truth about itself.

Two of the three get there by doing nothing: wiringOP honours upstream's
`WIRINGPI_SONAME_SUFFIX`, which defaults to empty, and WiringNP hardcodes an
unversioned soname already. The Odroid tree is autotools, and libtool derives
the soname from `-version-info` with no way to omit it, so the package rewrites
it with `patchelf` after the build.

What each package still does is **check**: that the tree's version agrees with
`pkgver`, and that the soname in the built library is unversioned. A versioned
soname is the exact fault this was rebuilt to remove, so it fails the build.

Upstream's own numbering disagreed with itself in every tree - WiringNP said 2.0
in its Makefiles and 2.20 in `gpio.c`; wiringOP said 2.58 in `VERSION` and 2.46
in `version.h`; the Odroid fork said 3.17.1, 3.9, 3.0 and 2.0.0 in its
changelog, `VERSION`, `AC_INIT` and pkg-config file. Each tree is harmonised to
the highest number it mentioned. Deliberately left alone: libtool's
`-version-info 2:0:0`, which is an ABI counter and not a release version,
`Standards-Version`, `AC_PREREQ`, dependency versions such as `libc6 (>= 2.31)`,
and historical changelog entries.

## Licensing

All three are LGPL and keep their own `COPYING.LESSER`, `LICENSE` and copyright
notices exactly as upstream shipped them. Nothing here replaces an upstream
copyright; the Pi-Star changes are additions alongside it.

## Updating a tree

Vendoring is a decision to stop tracking upstream, so there is normally nothing
to do. If a tree genuinely has to be refreshed: take the new upstream commit,
re-apply the relevant `pistar-changes/` diff, confirm it still compiles, update
the table above and regenerate the diff. The assertions in each `prepare()` are
what will tell you if a fix was lost.

---

<div align="center">

*Maintained by Andy Taylor (MW0MWZ)* · Copyright 2026 Andy Taylor (MW0MWZ)

</div>
