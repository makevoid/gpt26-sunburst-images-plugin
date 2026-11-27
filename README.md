# sunburst-images

A Claude Code skill for generating production image assets with
**OpenAI GPT Image 2.6 "Sunburst"** on fal.ai — character sheets, UI button kits
and icon sets, game HUDs, and light-novel background plates.

It ships **eight prompts originally tuned on GPT Image 2.5**, plus the historical
measurements behind them. All requests now default to **high thinking
(`reasoning_effort`) and high quality** on GPT Image 2.6 Sunburst. The prompts are the point: they
are in [`references/prompts.md`](plugins/sunburst-images/skills/sunburst-images/references/prompts.md)
in full, copy-pasteable, with the reasoning for each block.

## Install

```bash
claude plugin marketplace add makevoid/gpt26-sunburst-images-plugin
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

## Model and defaults

Endpoint: `openai/gpt-image-2.6/sunburst/text-to-image`.
Both custom prompts and every library entry send `reasoning_effort: "high"`
and `quality: "high"`. Override them independently with `--reasoning-effort`
and `--quality`. PNG remains the default; JPEG, WebP, GIF and SVG are supported.

```bash
"$SB" prompt --file my-prompt.md --quality high --reasoning-effort high
"$SB" prompt --file animation.md --format gif --frame-count 9 --frame-duration-ms 200
"$SB" prompt --file icon.md --format svg --svg-model gpt-6-astra
```

See [API settings](plugins/sunburst-images/skills/sunburst-images/references/api.md)
for the schema and limits. The [render findings](plugins/sunburst-images/skills/sunburst-images/references/findings.md)
come from 2.5; current defaults have not been visually benchmarked on 2.6.
The cut-out prompts retain their opaque key-colour backgrounds.

## Credentials

The skill contains no key material. It resolves yours at runtime from
`FAL_KEY`, `FAL_AI_API_KEY`, `FAL_AI_KEY` or `~/.fal_ai_api_key`, in that order,
and never writes it anywhere.

## Source

Originally built from [gpt-25-sunburst-skill](https://github.com/makevoid/gpt-25-sunburst-skill),
which contains the original 2.5 library and build tasks. This repository now
maintains the bundled 2.6 client under
`plugins/sunburst-images/skills/sunburst-images/scripts/lib`. Keep its prompt
settings and `references/prompts.md` aligned when editing them.

Run the offline regression checks with `ruby test/sunburst_test.rb`.

## License

MIT
