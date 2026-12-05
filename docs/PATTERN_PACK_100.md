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
- boards the shared solver cannot fully clear.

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
