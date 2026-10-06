# sunburst-images

A Claude Code skill for generating production image assets with
**OpenAI GPT Image 2.5 "Sunburst"** on fal.ai — character sheets, UI button kits
and icon sets, game HUDs, and light-novel background plates.

It ships **eight prompts that were generated and revised against the live
endpoint**, plus the measurements behind them. The prompts are the point: they
are in [`references/prompts.md`](plugins/sunburst-images/skills/sunburst-images/references/prompts.md)
in full, copy-pasteable, with the reasoning for each block.

## Install

```bash
claude plugin marketplace add makevoid/gpt25-sunburst-images-plugin
claude plugin install sunburst-images@makevoid-skills
```

Then set a fal.ai key — the skill ships none and reads yours at runtime:

```bash
export FAL_KEY=...            # or write it to ~/.fal_ai_api_key
gem install excon             # the only dependency
```

Ask Claude for an image and the skill takes it from there. Or drive the CLI
directly:

```bash
# the install path is version-pinned, so glob it rather than hardcoding a version
SB=$(echo ~/.claude/plugins/cache/makevoid-skills/sunburst-images/*/skills/sunburst-images/scripts/sunburst)

"$SB" doctor                                      # check the key, spends nothing
"$SB" list                                        # the prompt library
"$SB" show game_hud                               # a prompt + why it's written that way
"$SB" generate game_hud --out assets/
"$SB" generate --tag light_novel --out bg/
"$SB" prompt --file my-prompt.md --name key-art --size 2048x1152
```

Every image gets a `.json` sidecar recording the exact prompt, settings and
request id, because a good frame whose prompt you can't reconstruct is worth
very little.

## The prompt library

| key | makes |
| --- | --- |
| `character_sheet` | 3-view turnaround, head studies, labelled detail callouts |
| `expression_sheet` | 4×3 expression atlas, one face, keyable |
| `ui_buttons` | 4 controls × 3 states, software button kit, keyable |
| `ui_icon_set` | 16 monoline toolbar glyphs on one grid, keyable |
| `game_hud` | full 16:9 space-sim HUD with live readouts |
| `game_inventory` | diegetic inventory terminal, item grid + detail pane |
| `light_novel_rooftop` | unpopulated sci-fi exterior background plate |
| `light_novel_interior` | unpopulated sci-fi interior background plate |

Prompts are written as **labeled blocks** — `PURPOSE`, `SUBJECT`, `LAYOUT`,
`STYLE`, `PALETTE`, `TEXT`, `LIGHT`, `CAMERA/FRAME`, `TECHNICAL`, `EXCLUDE` —
so a revision is a one-block edit and you're comparing one variable rather than
two. The usual move is to take the closest entry, swap `SUBJECT` and `PALETTE`
for your project, and leave the structural blocks alone, since those are what
was tuned.

## Two findings worth knowing before you spend anything

**`background: transparent` does not give a crisp cut-out.** It returns
soft-matted, bloomed artwork — 10–13% of the canvas in partial alpha — and
prompting against it barely helps. Render on a flat key colour with `opaque` and
key it out locally: that came back fully opaque and pin sharp at a *lower*
quality tier and half the resolution.

| render | mode | quality | size | soft alpha | verdict |
| --- | --- | --- | --- | --- | --- |
| icons v1 | transparent | max | 1536 | 13.0% | blurred, heavy bloom |
| icons v2 (anti-glow prompt) | transparent | max | 1536 | 13.3% | unchanged |
| icons probe (dark strokes) | transparent | high | 1024 | 8.6% | still blurred |
| icons probe (flat backdrop) | **opaque** | high | 1024 | **0%** | pin sharp |

**Size presets are small.** `landscape_16_9` returns 1088×608 and `square`
returns 816×816. Explicit `2048x1152` costs the same request.

Both, with the rest of the measurements and a table of prompting failure modes,
are in [`references/findings.md`](plugins/sunburst-images/skills/sunburst-images/references/findings.md).

## Credentials

The skill contains no key material. It resolves yours at runtime from
`FAL_KEY`, `FAL_AI_API_KEY`, `FAL_AI_KEY` or `~/.fal_ai_api_key`, in that order,
and never writes it anywhere.

## Source

Built from [gpt-25-sunburst-skill](https://github.com/makevoid/gpt-25-sunburst-skill),
which holds the Ruby library, its test suite and the rake tasks that generate
this bundle. Edit the library there; `rake skill:build` regenerates the skill
and its prompt documentation so the two cannot drift.

## License

MIT
