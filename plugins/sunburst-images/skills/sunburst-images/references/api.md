# GPT Image 2.6 Sunburst API

Source: [fal OpenAPI schema](https://fal.ai/api/openapi/queue/openapi.json?endpoint_id=openai/gpt-image-2.6/sunburst/text-to-image).

Submit to `https://queue.fal.run/openai/gpt-image-2.6/sunburst/text-to-image`
with `Authorization: Key <token>`. Both the CLI and Ruby API explicitly send
`quality: "high"` and `reasoning_effort: "high"` by default, including all
library prompts. Thinking maps to `reasoning_effort`, independently of quality.

| Input | Values / limits | Default |
| --- | --- | --- |
| `prompt` | Required, 1–32,000 characters | — |
| `quality` | auto, low, medium, high, xhigh, max | high |
| `reasoning_effort` | low, medium, high | high |
| `image_size` | Preset, auto, or `{width, height}` | landscape_4_3 |
| `background` | auto, transparent, opaque | auto |
| `num_images` | 1–10; SVG requires 1 | 1 |
| `output_format` | png, jpeg, webp, gif, svg | png |
| `output_compression` | 0–100, JPEG/WebP only | omitted |
| `frame_count` | GIF only, 2–16 | 9 (server) |
| `frame_duration_ms` | GIF only, 20–2000, rounded to 10 ms | 200 (server) |
| `svg_model` | gpt-6-astra, gpt-5.5, gpt-5.4, gpt-5.6-terra, gpt-6-luna, gpt-6-sol | gpt-6-astra (server) |
| `sync_mode` | Boolean; true returns data URIs | false |
| `enable_safety_checker` | Boolean | true |

The CLI exposes `--reasoning-effort`, `--quality`, `--size`, `--background`,
`--num`, `--format`, `--frame-count`, `--frame-duration-ms` and `--svg-model`.
Compression and sync mode are Ruby API options. The downloader expects URLs;
use `save: false` with sync mode and handle the returned data URI yourself.

Size presets: `square_hd`, `square`, `portrait_4_3`, `portrait_16_9`,
`landscape_4_3`, `landscape_16_9`, `auto`. Concrete dimensions must be multiples
of 16, at most 3840 per edge, at most 3:1 aspect ratio, and contain 655,360 to
8,294,400 pixels. GIF size applies per frame; all frames and outputs share a
server-enforced request pixel budget. Reduce size or frame count if rejected.

Prefer the submit response's `status_url`, `response_url` and `cancel_url`.
For a bare request ID, the client uses `/openai/gpt-image-2.6/requests/{id}`
as specified by fal's [queue status documentation](https://fal.ai/docs/api-reference/inference-api/queue/status).
The generated model schema lists full endpoint paths for queue reads, but
fal's queue documentation explicitly requires the owner/app path without the
endpoint suffix.

Results contain an `images` array with a required `url` per image. Dimensions,
content type, filename and file size may be absent. Local JSON sidecars record
the actual request inputs, including both reasoning effort and quality.
