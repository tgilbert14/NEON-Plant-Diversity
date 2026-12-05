# Plant Diversity Explorer -> Driver knowledge package

Source app: NEON Plant Diversity Explorer (`DP1.10058.001`)

## Decision axes

- **Application contract trust: `VERIFIED`.** The current promoted query-snapshot
  family passed its nested-grain, deterministic-snapshot, recurrent-panel,
  source-receipt, manifest, export, responsive, Pages, and production-health
  contracts.
- **Ecological Driver disposition: `CONTEXT / HOLD DRIVER INGESTION / NO DRIVER
  BYTE CHANGE`.** App contract trust is not an ecological adoption receipt. No
  Plant Diversity value is authorized to enter a Driver evidence tally or change a
  Driver artifact from this package.

## Product and release identity

- Repository: `tgilbert14/NEON-Plant-Diversity`
- Product: NEON Plant Presence and Percent Cover `DP1.10058.001`
- Validated data candidate under review: `5309cd24b8fda0f140371244d60480b30d61d2ef` from refresh run `47556769286`
  (builder `9fa6709edc7a3dbd79a820ced30d1afc54474473`), reviewed on branch `review/2026-12-candidate`
- Previous data candidates: the 2026-10-26 RELEASE-2026 family (run `40364543238`, data commit `c5ec0be`, deployed by
  the PR #27 merge `d6a6d74` carrying PR #26), `a9fc28fdaebd318744dadde341c0cca55a91a899` (2026-10-21, deployed by the
  PR #23 merge `d39b8d4`) and `374fb704c548ca830f05c46d5fab1331e0027302` (2026-08); the 2026-11-07 candidate `33ece13`
  was never merged
- Current production: master `9fa6709` (the PR #34 merge, the 2026-10-26 receipt; live run `47556202729` passed)
- Candidate source family: one matching 46-site `plant-source-receipt-v2`, built `2026-12-05`, queried from `2013-01`
  through closed cutoff `2026-11-30`, NEON release `RELEASE-2026` (DOI 10.48443/9g4s-hq52), `neonUtilities 4.0.1`,
  receipt ID `PDE-DP1.10058.001-query-through-2026-11-30-sha256-bfb265d15db10e6b8fe93ad43ee4409a171cdf442698c3c311df6e5e649c5275`, raw-inventory digest `bfb265d15db10e6b8fe93ad43ee4409a171cdf442698c3c311df6e5e649c5275`, and a site index declaring `snapshot_contract =
  plant-snapshot-v2`. No observation, headline or site-index value changed: every site's occurrence and ground tables
  are identical to production's. Each bundle gains a fourth element, the per-visit `effort` table (32,202 rows), and
  the Atlas feed `data/annual_signals.rds` gains a filled `survey_month` (46 of 46 sites; its 876 rows are unchanged).
  Retained observations end in 2024.
- Production source family (master `9fa6709`): the 2026-10-26 RELEASE-2026 receipt, built `2026-10-26`, cutoff
  `2026-09-30`, raw-inventory digest `3e484580d6c3198cb9eff6c1e300a9da31fa18d82c91b31daae450408f19e6bc`, builder
  `486304df47c87068386d306b597a0655351b19fc`, `neonUtilities 4.0.2`.

## Unit, opportunity, and support

- Current-state unit (`plant-snapshot-v2`, 2026-10-18): two labelled site events.
  The grain event is the site's latest `(year, bout)` with 1, 10 and 100 m² rows,
  full-grain plots only, and carries every richness and species-area figure; the
  cover event is the latest complete 1 m² bout and carries every cover-weighted
  figure. The former per-plot latest-year snapshot was retired because NEON has
  surveyed the 10 and 100 m² subplots every other year since 2019 (changeLog
  16204/16207), which left 1 m² richness under a 400 m² label at 40 of 46 sites.
- Annual unit: one deterministic bout per plot-year over a recurrent plot panel.
- Registered spatial grains: 1, 10, 100, and 400 m² incidence; ocular cover only
  at 1 m².
- Percent cover is a relative composition index over supported records; it is not
  bare-ground share, biomass, productivity, or health.
- The source family does **not** preserve an explicit sampled-empty 1 m²
  opportunity ledger. Missing survey opportunity therefore stays missing and may
  not be manufactured as zero.
- Chao2 is the registered incidence-based finite-sample lower bound over supported
  1 m² opportunities. It is not a general effort correction or permission to
  invent sampled-empty units.

## Trusted app-local context

| Field | Meaning | Grain/support | Driver use |
|---|---|---|---|
| `plant_mean_richness_400m2` | mean species per 400 m² plot | grain event: full-grain plots of one labelled site `(year, bout)` | composition context only |
| `plant_introduced_cover_relative` | mean introduced relative ocular cover | cover event: supported plots and known 1 m² records of one labelled site bout | disturbance/composition context |
| `plant_native_cover_relative` | mean native relative ocular cover | same | composition context |
| `plant_unknown_nativity_share` | unknown/conflicted share | species and cover support | confidence/context |
| `plant_cross_scale_gap` | 400 m² minus 1 m² plot detections by introduced species | exact plot lists at both grains | review context only |
| `plant_reference_completeness` | overlap with one bundled NRCS reference list | reference coordinate and list size | documentation/QC context |
| `plant_support_*` | plots, incidence units, bout, years, source identity | explicit fields | mandatory eligibility metadata |

## Measured Driver compatibility

The 2026-08-04 immutable-object audit confirmed the 46-site promoted family but
classified annual eligible support and the site-year join as `UNMEASURED`. Without
the sampled-empty opportunity ledger, a calendar intersection would not establish
the registered annual denominator. The current Driver Plant pin is
`73c92c6c67f7c982eaae76950f718ce932ff7a52`; its consumed `data/sites` tree
differs from the promoted `8fc0824` family. A blind repin is therefore forbidden.
The 2026-10-26 family, now production, did not change that. Its rows equal the promoted family's except for the
exact duplicates the bundler now drops, but its receipts, raw digests and six site-index values differ, and the Driver
pin still names neither. Measured with the Atlas's own annual plant summary, a repin would change no richness,
plot count or sampling-unit count in any of 439 site-years. Hill q1 and q2 change in 96 site-years (at most about 2
effective species, TALL 2018), and introduced cover share in 72 (at most 0.86 points, SCBI 2015). Even after promotion, any repin must go through the measured join and old/new parity below.

The 2026-12-05 candidate `5309cd2` changes none of those measurements: its occurrence and ground tables are
`identical()` to the 2026-10-26 family's at all 46 sites, so a repin to it reads the same rows. It adds a fourth bundle
element, `effort`; the Atlas checks plant bundles through `b$occ` by name (its `scripts/test_helpers.R` schema check at
Atlas master `77068b8`), so the extra element does not change what a repin reads. The effort table records, per
plot-visit and grain, the subplots with any raw row and those NEON marked `samplingImpractical`; it is raw material for
gate item 2 below, but it has not been reviewed as a sampled-opportunity ledger. The feed's new `survey_month` is not
read by Atlas master `77068b8`, which references neither `annual_signals.rds` nor `survey_month`.

This yields four separate facts:

- app contract trust is `VERIFIED`;
- source provenance is complete for the promoted query snapshot;
- annual Driver eligibility and join support remain `UNMEASURED`; and
- ecological vote eligibility remains `CONTEXT / HOLD`.

## Explicit exclusions

- richness as productivity, biomass, standing stock, or ecosystem health;
- raw site richness as an equal-effort national ranking;
- per-site climate or phenology association as a Cascade edge;
- cross-scale occurrence as temporal spread or management priority;
- expected-list mismatch as error or survey incompleteness; and
- Plant Diversity green-up as a duplicate of the Phenology app's owned timing
  signal.

## Driver eligibility gate

Driver may reconsider a Plant field only after one reviewed package provides:

1. the exact promoted source and estimator identities;
2. a sampled-opportunity ledger that distinguishes supported zero from missing;
3. one-bout-per-plot-year and recurrent/common-grain support receipts;
4. a measured eligible Driver site-year join rather than a roster intersection;
5. an independent adapter that does not execute the sibling app;
6. missing/unknown/conflict, uncertainty, and descriptive-only semantics; and
7. old/new data, search, export, and claim parity.

Until then, Driver may link to Plant Diversity as a trusted companion and show its
methods or composition context, but it may not add Plant values to evidence tallies.

## Reusable engineering and design learning

- A complete query receipt closes source provenance; it does not create a missing
  sampling-opportunity table or authorize ingestion.
- Candidate, data merge, runtime, documentation/default, and deployed identities
  are separate receipts and must not be collapsed into one moving commit.
- Every Driver result should link to the owning app, estimator contract, support,
  source-receipt fields, and exact source identity.
- Keep composition, phenology, and slow standing structure distinct: Plant
  Diversity owns composition, Plant Phenology owns timing, and Vegetation Structure
  owns channel-qualified standing-structure context.
- The producer-state correction remains descriptive: richness is grain-dependent
  composition and may rise through exotic addition; it is not a productivity rung.

Learning classes: `app-local`, `suite-platform`, `scientific-contract`, and
`Driver-impacting` (context/held; no byte change).

## Publication receipt

2026-12-05 candidate (not yet promoted):

- Refresh run `47556769286` (`workflow_dispatch` on master `9fa6709`), builder `9fa6709edc7a3dbd79a820ced30d1afc54474473`;
  candidate commit `5309cd24b8fda0f140371244d60480b30d61d2ef` on `automation/plant-diversity-data-refresh`, reviewed on
  `review/2026-12-candidate`. Earlier runs that day: `47524657662` (scheduled; fetch lane below the token floor, fixed
  by PR #32), `47541381356` (no content change, nothing published) and `47547107958` (a test pinned to the old bundles,
  fixed by PR #34).
- Candidate `data/site_index.rds` SHA-256 (committed bytes): `f13a5547a5e79171618f1ce95f92945ff1dc64577306f352c4f768680618651b`
  (values identical to production's; only the receipt attributes differ). `data/annual_signals.rds` SHA-256:
  `8a1a28dba8bce4560c6ad6aa529236523cf6d9f2d4ec0b843fdb0d710768e2d9`. The bot commit's runtime receipt
  (`sha256:ab5bb6f9fd714b237b53a8ae058465e7cd7f96d7f10d63531cbdc398e392471e`, `manifest.json` SHA-256
  `9552885ee3c42b13b8f5a7281e8126b8b36d89d356fe85587f285175046de8e5`) left out `data/climate.rds`, which the refresh
  stage does not copy; the review branch carries the corrected runtime receipt
  `sha256:99eaa1b4a49d9b8bb9622aef179a7bef20b82a350bd0d6254ff68450705231ac` and `manifest.json` SHA-256
  `996063b31160404a1c81b93c7a85223f21b80a0e0fd66d15bbe99a40bcda7dd2` (Plant Source Receipt). No data byte differs from the bot commit.
- Exact-head CI run, merge commit, Pages, Connect, and production-health runs: to be recorded at promotion.

2026-10-26 RELEASE-2026 candidate, deployed: refresh run `40364543238`, data commit
`c5ec0becef5e64f73cdb893b15ec5e1c7ee41d62`, PR #26 exact-head validator `40372114985`, master merge `d6a6d74`
(PR #27, carrying PR #26) on 2026-12-05 with validator `47465931888` and production verification `47465931903`;
site-index SHA-256 `a47a9b3b0ed6fff6889c2637c356a543b09d7572cdcd195b372c318c2252b374`. It is served today by master
`9fa6709` (live run `47556202729`).

2026-10-21 candidate, deployed: candidate `a9fc28fdaebd318744dadde341c0cca55a91a899` (run `39546911504`), PR #23
merge `d39b8d4`, exact-head validator `39551161098`, post-deploy smoke `39615036337`; site-index SHA-256
`44600682c60ecc56d74d54da3bfac9d388dbd6d10dfe67ec34ecfebd8644dd4c`.

2026-08 promotion record (its site-index SHA-256 still matches master `280539c`;
the manifest has changed since and is not re-recorded here):

- Validated data candidate: `374fb704c548ca830f05c46d5fab1331e0027302`.
- Source-data merge: `a060ee64909431f7c694d32be9729f03cb7b04e0`.
- PR #14 exact-head validation: `30826586359`; refreshed production/runtime merge:
  `8fc0824493a52a1a7ca2054852a5d84b264a9c8c`.
- Current documentation/default commit:
  `72924657ab93a05d28297616ed337bf55d4c8fbc`.
- Current-default validation: `30828066796`; Pages: `30828064229`; production
  health: `30828072298`.
- Current manifest SHA-256:
  `d7e24b0df9d25657a8999b855ed7ad92f37e3c5b45556464cc5fa10a8baaa938`;
  current site-index SHA-256:
  `1addb5ae4e5adcc3bce64016ea0a7ecce0b987b184949187742f404cc46a424a`.

## Driver decision and next dependency

Current decision: `CONTEXT / HOLD DRIVER INGESTION / NO DRIVER BYTE CHANGE`. The
current app contract and refreshed production family are trusted. The first
dependency that can change the ecological decision is an explicit sampled-
opportunity ledger, followed by a measured eligible join, independent adapter, and
old/new parity. Until all four clear, preserve Plant Diversity as non-voting
composition context and make no Driver byte change.
