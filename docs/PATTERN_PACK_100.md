# Pathbreak — Pattern Pack 100

**Status:** candidate content pack; human playtest pending  
**Branch:** `codex/pattern-level-pack-100`  
**Base:** `codex/production-level-studio-v1`

This branch adds **100 patterned puzzle candidates as Levels 11–110** without changing Levels 1–10.

## Content design

The pack uses 25 recognizable motif families with four distinct layouts each:

1. Heart
2. Diamond
3. Arrow
4. Lightning
5. Leaf
6. Moon
7. Sun
8. Flower
9. Star
10. Ring
11. Wave
12. Mountain
13. Tree
14. Fish
15. Shield
16. Crown
17. Hourglass
18. Flame
19. Gem
20. Key
21. Butterfly
22. Infinity
23. Spiral
24. Maze
25. Cross

The four variants change stroke decomposition and orientation/transform, so these are structured pattern boards rather than random scatter.

## Locked Pathbreak rules

- Each piece is an independent ordered path.
- Cells are stored **tail → head**.
- Every segment is cardinally adjacent.
- The compatibility direction is derived from the final segment.
- No cell is shared by two pieces.
- Every generated board has at least one full solver-clearable removal sequence.
- Existing gameplay movement, snake/uncoil and hint rules are unchanged.

## Quality status

These 100 files are **candidates**, not automatically approved launch content. Solver validity is necessary but does not prove human difficulty, pattern readability, or fun.

Production gate:

`validate → real-game preview → human playtest → tune → approve`

The manifest at `data/pattern_pack_100_manifest.json` records motif, variant, structural difficulty label, piece count and opening count for each level.

## Validation

Run:

```bash
"$GODOT" --headless --path . --script tests/test_pattern_pack_levels.gd
```

Expected:

```text
Pattern pack levels: 100/100 passed
```
