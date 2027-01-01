import { readFileSync, mkdirSync, writeFileSync } from "node:fs";
const flights = [
  { slug: "blueshift", name: "Blueshift", eyebrow: "blue / acceleration", line: "A quiet star field opens into a fast, rolling blue tunnel.", detail: "Near stars stretch first. A pulse at the center opens the wall, then the tunnel carries you forward.", color: "#5fd4ff", icon: "blueshift", video: "blueshift", image: "blueshift", controls: "tv-controls.jpg", mode: "Exposure" },
  { slug: "farpoint", name: "Farpoint", eyebrow: "copper / destination", line: "A distant sun waits beyond blue gas and dark folds.", detail: "Clouds approach in layers while fine stars break around a warm, unreachable point.", color: "#e1b077", icon: "farpoint", video: "farpoint", image: "farpoint", mode: "Destination" },
  { slug: "crimson-drift", name: "Crimson Drift", eyebrow: "scarlet / storm", line: "A red storm rolls across the glass.", detail: "Deep cloud pockets move toward the viewer. Lightning briefly reveals the folds inside.", color: "#ff645e", icon: "crimson-drift", video: "crimson-drift", image: "crimson-drift", mode: "Lightning" },
  { slug: "emberfall", name: "Emberfall", eyebrow: "orange / cinders", line: "Glowing fragments tumble through a dark current.", detail: "Small sparks keep their distance while larger cinders flare, blur and pass close by.", color: "#ff9f5d", icon: "emberfall", video: "emberfall", image: "emberfall", mode: "Crosswind" },
  { slug: "prism-run", name: "Prism Run", eyebrow: "white / dispersion", line: "Fine stars cross a black sky with a trace of color.", detail: "Long trails stay restrained. Look closely and a blue, gold or ruby edge appears at the tip.", color: "#d9d5ff", icon: "prism-run", video: "prism-run", image: "prism-run", mode: "Dispersion" },
  { slug: "slipstream", name: "Slipstream", eyebrow: "blue / bank", line: "Bank through a deep channel of bending light.", detail: "Broad shafts sweep across your path while stars rush at different depths and speeds.", color: "#83c8ff", icon: "slipstream", video: "slipstream", image: "slipstream", mode: "Course" },
  { slug: "warp-drive", name: "Warp Drive", eyebrow: "blue + amber / horizon", line: "The original horizon flight for a quiet screen.", detail: "Blue and amber light streams toward a destination that never quite repeats.", color: "#7dbdff", icon: "warp-drive", video: "warp-drive", image: "warp-drive", mode: "Preset", original: true },
];

const media = (kind, file) => `/media/${kind}/${file}`;
const bySlug = (slug) => flights.find((flight) => flight.slug === slug);

function header(active = "") {
  return `<header class="topbar"><a class="mark" href="/" aria-label="Warp flights home"><span class="mark-dot"></span><span>WARP</span></a><nav aria-label="Primary"><a class="${active === "flights" ? "active" : ""}" href="/#flights">Flights</a><a class="${active === "pack" ? "active" : ""}" href="/#pack">Pack</a><a href="/support/">Support</a></nav><a class="button button-small" href="/#flights">Explore <span>↘</span></a></header>`;
}

function footer() {
  return `<footer class="footer"><div><a class="mark" href="/"><span class="mark-dot"></span><span>WARP</span></a><p>Seven original flights, rendered locally.</p></div><nav aria-label="Footer"><a href="/support/">Support</a><a href="/privacy/">Privacy</a><a href="https://warpdrive.v1be.codes/">Original Warp Drive ↗</a><a href="https://github.com/ckorhonen/warp-drive">GitHub ↗</a></nav><small>© 2026 v1be codes</small></footer>`;
}

function video(flight, className = "") {
  return `<video class="flight-video ${className}" muted loop playsinline preload="none" poster="${media("poster", `${flight.image}.jpg`)}" aria-label="${flight.name} preview"><source src="${media("video", `${flight.video}.mp4`)}" type="video/mp4"></video>`;
}

function flightCard(flight) {
  return `<article class="flight-card" style="--flight-color:${flight.color}"><a class="flight-card-media" href="/${flight.slug}/">${video(flight)}<span class="card-index">${String(flights.indexOf(flight) + 1).padStart(2, "0")}</span><span class="card-open">Open flight&nbsp; ↗</span></a><div class="flight-card-body"><div><p class="overline">${flight.eyebrow}</p><h3><a href="/${flight.slug}/">${flight.name}</a></h3></div><img class="flight-icon" src="${media("icon", `${flight.icon}.webp`)}" width="48" height="48" loading="lazy" alt="${flight.name} app icon"><p>${flight.line}</p></div></article>`;
}

function home() {
  const hero = flights[0];
  return `${header("flights")}<main id="content"><section class="hero"><div class="hero-backdrop">${video(hero, "hero-video")}<div class="hero-shade"></div></div><button class="motion" hidden type="button">Play preview</button><div class="hero-copy"><p class="overline light">A collection of real-time flights</p><h1>Make room<br><em>for distance.</em></h1><p class="hero-lede">Seven quiet, screen-filling journeys for Apple TV and Mac. Each frame is drawn locally in Metal, with no account, ads or audio.</p><div class="hero-actions"><a class="button" href="#flights">See the flights <span>↓</span></a><a class="button button-ghost" href="#pack">Explore the pack</a></div><div class="hero-meta"><span>Apple TV + Mac</span><span class="meta-rule"></span><span>One-time purchase</span></div></div><div class="hero-scroll">Scroll to explore <span>↓</span></div></section><section class="statement shell"><p class="overline">01 / THE COLLECTION</p><div class="statement-grid"><h2>A different<br><em>kind of screen time.</em></h2><div><p>There is no story to keep up with and nothing to win. Choose a flight, find a pace and let the room become a window.</p><p class="muted">Built for long looks. Designed to be left alone.</p></div></div></section><section class="flights-section shell" id="flights"><div class="section-head"><div><p class="overline">02 / SEVEN FLIGHTS</p><h2>Pick a direction.</h2></div><p>Choose a flight to see it in motion and explore its controls.</p></div><div class="flight-grid">${flights.map(flightCard).join("")}</div></section><section class="pack shell" id="pack"><div class="pack-art"><div class="pack-orbit orbit-a"></div><div class="pack-orbit orbit-b"></div><span class="pack-number">07</span></div><div class="pack-copy"><p class="overline">03 / WARP COLLECTION PACK</p><h2>All seven,<br><em>one horizon.</em></h2><p>Each flight is planned at <strong>$1.99 USD</strong> for Apple TV and Mac. The seven-flight pack will be <strong>$9.99 USD</strong>, a saving of $3.94. The pack will follow once all seven flights qualify and Apple approves the bundle.</p><span class="status-pill"><i></i> Pack planned for review</span></div></section><section class="platforms shell"><div class="platform"><span class="platform-number">A</span><div><p class="overline">Apple TV</p><h3>Open. Choose. Drift.</h3><p>Use the remote to change the look, adjust speed and set a sleep timer. The app stays in the foreground while the flight runs.</p></div></div><div class="platform"><span class="platform-number">M</span><div><p class="overline">Mac</p><h3>A quiet desk, too.</h3><p>Every flight has a native viewer and a signed Mac screensaver download. Pause a frame or leave it moving.</p></div></div></section></main>${footer()}`;
}

function detail(flight) {
  return `${header("flights")}<main id="content"><section class="detail-hero" style="--flight-color:${flight.color}"><div class="detail-media">${video(flight, "detail-video")}<div class="hero-shade"></div></div><button class="motion" hidden type="button">Play preview</button><div class="detail-copy shell"><a class="back-link" href="/#flights">← All flights</a><p class="overline light">${flight.eyebrow}</p><h1>${flight.name}</h1><p>${flight.detail}</p><div class="detail-meta"><span>Apple TV + Mac</span><span>Planned $1.99 USD</span><span>Rendered locally</span></div></div></section><section class="detail-body shell"><div class="detail-intro"><p class="overline">${flight.mode} / ${flight.name.toUpperCase()}</p><h2>A closer look<br><em>at the controls.</em></h2></div><div class="detail-copy-block"><p>${flight.guide}</p><p class="muted">On Apple TV, press Select to adjust your flight. On Mac, move the pointer to reveal the controls, then press Space to pause or Shift-Command-E to save a still.</p><a class="button" href="https://github.com/ckorhonen/${flight.original ? "warp-drive" : "warp-" + flight.slug}/releases">Download the Mac screen saver ↗</a></div></section><section class="detail-gallery shell"><video controls playsinline preload="none" poster="${media("screen", `${flight.image}.png`)}" aria-label="${flight.name} full preview" src="${media("video", `${flight.video}.mp4`)}"></video><div class="gallery-note"><span class="overline">WATCH THE FLIGHT</span><p>Original procedural artwork, generated in real time.</p></div></section>${flight.original ? `<section class="original-note shell"><p class="overline">THE ORIGINAL</p><h2>Warp Drive also lives at<br><em>warpdrive.v1be.codes.</em></h2><a class="text-link" href="https://warpdrive.v1be.codes/">Visit the original site ↗</a></section>` : ""}</main>${footer()}`;
}


const guides = {
  "blueshift": "Switch Exposure from Shutter to Long trails and watch the same stars draw longer paths. Try Coast for a slow roll or Rush for a faster pass.",
  "farpoint": "Choose Distant, Approach or Eclipse under Destination. Vary the sunlight and the density of passing stars to change how much of the sky shines through.",
  "prism-run": "Set Dispersion to Pure light for white trails or Split light for a stronger spectrum. Change the size of the halo and the number of stars in view.",
  "slipstream": "Set Course to Port or Starboard to hold a direction, or choose Banking to let the view turn. Adjust the light shafts and flow density separately.",
  "crimson-drift": "Set Lightning to Still for a quiet drift, Natural for occasional flashes or Storm for a more active sky. Change cloud cover and radiance independently.",
  "emberfall": "Change Crosswind from Turbulent to Updraft or Downpour. Take the heat down for a gentle shower of sparks or fill the screen with bright, fast fragments.",
  "warp-drive": "Try Drift for a slower crossing, Flare for a rush of warm light or Frost for a cool, clear sky. Fine-tune the density and glow of the stars."
};

const template = readFileSync("src/template.html", "utf8");
for (const flight of flights) flight.guide = guides[flight.slug];
for (const flight of [null, ...flights]) {
  const folder = flight ? flight.slug + "/" : "";
  let html = template.replace('<div id="app"></div>', () => flight ? detail(flight) : home());
  if (flight) {
    html = html.replaceAll("Warp / flights for a quiet screen", flight.name + " / Warp")
      .replace("https://warp.v1be.codes/\"", "https://warp.v1be.codes/" + folder + "\"")
      .replace("poster/blueshift.jpg", "poster/" + flight.slug + ".jpg")
      .replace("Seven quiet, real-time flights for Apple TV and Mac. Rendered locally in Metal.", flight.line);
  }
  mkdirSync("public/" + folder, { recursive: true });
  writeFileSync("public/" + folder + "index.html", html);
}
