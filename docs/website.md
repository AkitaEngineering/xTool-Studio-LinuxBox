# LinuxBox product website

The static site lives in [`site/`](../site/). Open `site/index.html` to preview it locally. For the clipboard button and normal HTTP asset loading, run `python3 -m http.server 8000 --bind 127.0.0.1 --directory site` from the repository root and open `http://127.0.0.1:8000/`.

## Publish on GitHub Pages

1. In the repository’s **Settings → Pages**, set the publishing source to **GitHub Actions**.
2. Run **Publish product website** from the Actions tab, or push a change to `site/` on `main`. The workflow uploads `site/` to the project Pages URL, `https://akitaengineering.github.io/xTool-Studio-LinuxBox/`.
3. After publishing, submit `https://akitaengineering.github.io/xTool-Studio-LinuxBox/sitemap.xml` in Google Search Console and Bing Webmaster Tools.

The canonical URL, social image URLs, structured data, sitemap, and `llms.txt` use the project’s GitHub Pages URL. Update them together if the hostname or project path changes. The project hosts `robots.txt` under its own path. Crawlers read the policy at the hostname root, so any host-wide rules belong at `https://akitaengineering.github.io/robots.txt` or the root of a future custom domain. The site serves its content as HTML and allows indexing in the page’s robots metadata.

## Visual assets

- [`engraving-workshop.webp`](../site/assets/engraving-workshop.webp) was generated with the built-in image generation tool. It is labeled as an illustration on the site and also used in the social preview.
- [`linuxbox-penguin.png`](../site/assets/linuxbox-penguin.png) was generated with the built-in image generation tool for the site header, footer, favicon, and social preview.
- [`xtool-studio-screenshot.webp`](../site/assets/xtool-studio-screenshot.webp) captures the xTool Studio 1.9.11 first-run dialog through the LinuxBox launcher on Wine 11.23, using a temporary Wine prefix and virtual display.
- [`linuxbox-install-preview.webp`](../site/assets/linuxbox-install-preview.webp) captures the terminal output of `./install.sh --dry-run --yes` from LinuxBox v1.1.0.
- Manrope is self-hosted under the [SIL Open Font License](../site/assets/manrope-OFL.txt).

### Illustration prompt

> Use case: photorealistic-natural. Create a very high-quality editorial hero photograph for an independent Linux software project for laser engraving. 4:3 horizontal frame. Camera looking down at 35 degrees over a dark graphite steel honeycomb laser cutter bed. Resting on the bed is one beautifully crafted circular laser cut birch plywood panel with fine concentric contour lines like a topographic map and subtly scorched dark edges, next to two small offset wood sample pieces showing engraved linework. Close crop, bold circle slightly to the right and fully legible, dark grid showing through toward edges. A few specks of sawdust, no clutter. Directional warm amber task light from upper left, natural black shadows and subtle warm wood grain, editorial photography for a high-end independent workshop magazine, muted copper and charcoal without any neon effects. No visible laser beam, flame, device branding, logos, people, text, letters, numbers, or watermark. Make the birch and engraving sharply detailed.

### Logo prompt

> Design an original LinuxBox product logo. A front-facing penguin with a charcoal-black silhouette, a warm ivory belly, and a single thick terracotta X centred on its belly. Use simple solid shapes, tiny ivory eyes, and a small amber beak and feet. Make the penguin confident and friendly, with a compact symmetrical silhouette and an X that stays readable at favicon size. Centre the full penguin on a transparent square canvas with a little padding. Flat colours only. No wording, border, badge, shadow, or background.
