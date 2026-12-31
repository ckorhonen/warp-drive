# Warp collection site

Run `bun src/build.mjs` from this directory after editing the template or the seven flight descriptions. Both the homepage and flight pages are static HTML, so the store links also work with JavaScript disabled. Support and privacy pages live directly under `public/`.

Use `wrangler dev` to preview the site. Check direct navigation, playback and reduced motion on desktop and mobile. Run `wrangler deploy --dry-run` before an authorized production deployment. This Worker serves warp.v1be.codes only. The original Warp Drive site runs separately.
