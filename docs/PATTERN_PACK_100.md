# Pathbreak — 100 Unique Pattern Gallery

**Branch:** `codex/pattern-level-pack-100`  
**Status:** candidate content pack; local regression + human playtest pending.

## Product decision

The earlier 25-motifs × 4-variants plan is retired.

Levels **11–110 now use 100 different named patterns**. A level may share the same Pathbreak rules, but it must not simply be a rotated/reflected variant of another motif.

## Galleries

- **Living World** — plants, weather and natural shapes
- **Creature Gallery** — animals and creature silhouettes
- **Objects & Adventure** — architecture, tools and travel icons
- **Everyday Signals** — household, technology and music
- **Symbol Lab** — geometric, symbolic and abstract art

Level 11 intentionally starts with **Heart** as the signature pattern.

## Uniqueness rules

The pack test rejects:
- duplicate pattern names;
- duplicate occupied-cell silhouettes;
- invalid ordered paths;
- overlaps/out-of-bounds cells;
- boards with no opening;
- boards the shared solver cannot fully clear;
- boards where every piece is already escapable;
- boards where more than 60% of pieces are immediately escapable.

The last two rules are enforced centrally by `LevelQualityAnalyzer`. A valid pattern must contain real dependency logic, not only recognizable art.

Every piece remains an independent canonical **tail → head** path and the compatibility direction comes from its final segment.

## Important quality status

Automation proves validity and uniqueness. It does **not** prove that every icon is immediately recognizable, fun, well-balanced, or correctly rated for difficulty.

The approval loop remains:

`validate → preview on real gameplay → human recognition/playtest → tune → approve`

## Content idea carried forward

Use the pattern name as a collection/reveal reward rather than an answer:

- before solve: show only the board and gallery;
- after solve: reveal the artwork title, e.g. **“Heart Complete”**;
- build a Gallery/Collection screen showing completed silhouettes;
- special packs can later use seasonal or themed art without changing the core puzzle rules.

This makes Pattern content part of Pathbreak identity instead of decorative level naming.


## Logic repair — 2026-12-05

The first generated pass proved that “solver-clearable” was too weak a requirement. Some artwork boards had most or all pieces free immediately.

The pack was repaired in two stages:

1. reverse ordered paths when the same silhouette can create stronger blocking;
2. re-partition or slightly densify only the weak silhouettes when endpoint reversal is insufficient.

The production rule is now:

`recognizable pattern + valid paths + solver clear + meaningful blocked dependencies`

The old numeric `structural_score` field was removed because it was stale after these repairs and was never a validated player-difficulty measurement.
