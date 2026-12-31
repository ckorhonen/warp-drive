const hero = document.querySelector('.hero-video, .detail-video');
const toggle = document.querySelector('.motion');
const motion = matchMedia('(prefers-reduced-motion: reduce)');
if (hero && toggle) {
  toggle.hidden = false;
  const label = () => toggle.textContent = hero.paused ? 'Play preview' : 'Pause preview';
  hero.onplay = hero.onpause = label;
  function play() {
    hero.muted = true;
    hero.play().catch(label);
  }
  toggle.onclick = () => hero.paused ? play() : hero.pause();
  motion.addEventListener('change', () => { if (motion.matches) hero.pause(); });
  if (!motion.matches) play();
  const player = document.querySelector('.detail-gallery video');
  if (player) player.onplay = () => hero.pause();
  for (const card of document.querySelectorAll('.flight-card-media')) {
    const clip = card.querySelector('video');
    card.onpointerenter = () => { if (!motion.matches) clip.play().catch(() => {}); };
    card.onpointerleave = () => clip.pause();
  }
}
