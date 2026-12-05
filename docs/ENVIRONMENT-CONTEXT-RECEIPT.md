# Environment Context Receipt

Status: versioned static context; provenance is partial and this layer is not a Driver evidence source.

2026-08-03 plant-refresh review: candidate `374fb704c548ca830f05c46d5fab1331e0027302` carries the environment directory byte-for-byte from parent `1734840a4f09e7acee356431ea1e57e9a637fb31`; both Git tree IDs are `3825e1f68fd6c99367d3959b64086a849c57538d`. No environment row, source label, or cutoff changed. The 34 site reference artifacts are likewise unchanged; only `data/expected/completeness_index.rds` was rebuilt against the refreshed plant snapshots.
2026-10-21 plant-refresh review: candidate `a9fc28fdaebd318744dadde341c0cca55a91a899` carries the environment directory byte-for-byte from master `280539c8713c16b6b13d47d5916e0f50a10edd24`; both Git tree IDs are `3825e1f68fd6c99367d3959b64086a849c57538d`, the same tree as the 2026-08-03 review. No environment row, source label, or cutoff changed. The 34 site reference artifacts and `data/expected/completeness_index.rds` are also carried unchanged from master (both `data/expected` tree IDs are `ddafa2a7667de6b6e375fb43a256b4fdd8464d08`); the completeness index had already been rebuilt under `plant-snapshot-v2` on master by PR #20, which is where STER and KONA moved to `pct_detected NA` with status "cropland: no native reference applies" and SRER to 52% (26 of 50).

2026-10-26 RELEASE-2026 review: the candidate from refresh run `40364543238` carries the environment directory byte-for-byte from master `d2b9f56` (Git tree `3825e1f68fd6c99367d3959b64086a849c57538d`, the tree of the 2026-08-03 and 2026-10-21 reviews), and the 34 site reference artifacts unchanged. The completeness index was rebuilt from the candidate bundles to the same bytes. Neither the release pin nor the plant change log dates or relabels these overlays.

2026-12-05 review of candidate `5309cd2` (refresh run `47556769286`, query through 2026-11-30): the environment directory is byte-for-byte master `9fa6709`'s (Git tree `3825e1f68fd6c99367d3959b64086a849c57538d` again), and so is `data/expected` (tree `bdc5161545501f8cbaee6c871a691f56f55af12e`: the 34 references, and the completeness index, which both builds of the run rebuilt to the same bytes). The Daymet climate bundle `data/climate.rds` and the driver table `data/driver_priors.csv`, which the climate card reads, are unchanged too (blobs `42a9837afff9b6c9b55e9f47cdc93b5744831ed1` and `317875883b76b21f030a46253cfc5883b285b1e7`). No environment row, source label or cutoff changed, and the later plant query boundary does not date or relabel these overlays.

## Identity

- Inventory: 46 monthly `data/env/<SITE>.rds` overlays.
- Introduced to this repository: commit `b088d23ba49774d0bccd52cfd44774ca0a220091`, 2026-06-19.
- Recorded coverage in that source commit: monthly 2014–2026 climate and phenology context.
- Recorded fields: precipitation, air temperature, flowering, green-up, and sparse fruiting context.
- Upstream construction: copied from an already-built NEON suite overlay; the original per-product query IDs, download receipt, and transformation run were not preserved in this repository.

That missing upstream receipt is a real limitation. The app may use these bytes for clearly labelled short-record context, but they cannot support a promoted Cascade edge, causal statement, or independently reproducible data refresh.

## Release contract

- Plant-product refreshes do not silently relabel these overlays with the plant cutoff.
- The plant family's query interval, build date, source digest, and builder commit likewise do not date or relabel the environment overlays; see [Plant Source Receipt](PLANT-SOURCE-RECEIPT.md).
- The environment bytes are carried forward unchanged unless a separate reviewed environment rebuild replaces all 46 files.
- Every release verifies the exact 46-site filename/siteID mapping, monthly key/date consistency, finite/range constraints, and the public runtime receipt that hashes all environment files.
- A future environment rebuild must add source product IDs, query parameters, cutoff, transformation code/version, licenses, row counts, and per-file checksums before promotion.

## Driver disposition

Environment results from Plant Diversity remain exploratory, context-only, and excluded from Driver/Cascade promotion. Plant Phenology owns suite phenology timing; a future registered climate or ecosystem-flux app must own any inferential driver signal.
