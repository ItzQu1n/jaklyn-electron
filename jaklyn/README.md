# Jaklyn Engine

Our custom Electron build: Electron 33.4.11 plus Jaklyn patches. This folder is
the only place our own engine changes live, so they survive an upstream resync.

## Contents

- `build.sh` - one-command build (applies patches, generates GN if needed, runs ninja)
- `patches/*.patch` - patches against the Chromium/Electron source, applied in name order

## Building

```bash
# first time only (see the browser repo's docs/ENGINE_PROGRESS.md for the setup)
gclient sync
gclient runhooks

# every build
jaklyn/build.sh --gen     # regenerate GN and build
jaklyn/build.sh           # incremental build
```

The output binary is `src/out/Release/electron`.

The host needs `depot_tools` on PATH and a pkg-config sysroot; on Sebastian's
machine that is `~/electron-build/env.sh` (source it automatically via
`JAKLYN_ENV`).

## Adding a patch

Make the change in the Chromium checkout, then export it:

```bash
cd src
git diff -- path/to/file > electron/jaklyn/patches/0002-my-change.patch
```

Next build applies it automatically (and skips it when already applied).

## Notes

- `0001-gperf-fallthrough.patch` - newer gperf emits its own fallthrough
  annotation, which clashed with the one `gperf.py` adds.
- Version tags are not fetched by default, so `--version` reports
  `v0.0.0-no-git-tag-found` unless the checkout has tags.
