# Biome 2.6.9 scan regression with pnpm `node_modules` (biomejs/biome#13588)

With a project-domain rule enabled (`nursery/noFloatingPromises`), Biome 2.6.9
spends about 3× longer than 2.6.8 in the initial `scan_folder` step when
`node_modules` uses pnpm's symlinked layout. The same dependencies installed
with npm's flat layout show no difference between versions.

`src/index.ts` imports nothing. The dependencies in `package.json` are only
there to give `node_modules` a realistic size (about 850 packages).

## Steps

```sh
pnpm install --ignore-scripts
./compare.sh
```

`compare.sh` lints `src/index.ts` 3 times with each version, then reads the
`scan_folder` span time from a `--log-level=tracing` log.

## Results (Linux x86_64, pnpm 12.21)

| | 2.6.8 | 2.6.9 |
|---|---|---|
| `biome lint src/index.ts` | ~230 ms | ~540 ms |
| `scan_folder` | ~140 ms | ~440 ms |
| same deps, npm layout | ~185 ms | ~185 ms |
| `--skip=nursery/noFloatingPromises` | | ~40 ms |

To compare with npm's flat layout:

```sh
rm -rf node_modules
npm install --ignore-scripts --legacy-peer-deps
./compare.sh
```

The difference grows with the number of packages. In a private monorepo with
about 2,900 pnpm packages, `scan_folder` goes from under 1 ms to 1.56 s on a
directory containing only config, `node_modules` and one empty file. In the
full repo, every lint run goes from 2.4 s to 6.9 s.
