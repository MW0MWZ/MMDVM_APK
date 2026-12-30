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

## What is still done at build time

The soname. It is read from upstream WiringPi's `VERSION` file during
`prepare()`, because it has to match whatever the `wiringpi` package produced
for the Raspberry Pi images - MMDVM-Display is linked against that soname and is
built once for armhf and shared. Baking a literal into these trees would work
until upstream bumped and then break every board at once, so `version.h`, the
`gpio.c` `VERSION` define and the NanoPi's Makefile link lines are still
generated or rewritten per build.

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
