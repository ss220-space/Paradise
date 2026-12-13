import { setupTraumaTips } from 'common/trauma/tips';

setupTraumaTips();

// SSchat can deliver a card after its first state update. Keep only the last
// live examination. Older cards keep their descriptions but lose their outlines.
type TraumaUpdate = {
  card: string;
  states?: string;
  closed?: boolean;
  html?: string;
};

let live: TraumaUpdate | undefined;
let targets: HTMLAnchorElement[] = [];
let current: HTMLElement | null = null;
let replacement: string | undefined;

function paint(links: HTMLAnchorElement[], update?: TraumaUpdate) {
  for (const [i, icon] of links.entries()) {
    icon.classList.toggle('TraumaDoll--ready', update?.states?.[i] === '1');
  }
}

export function updateTraumaDoll(update: TraumaUpdate) {
  if (update.closed && live?.card !== update.card) {
    return;
  }
  if (update.closed || live?.card !== update.card) {
    paint(targets);
    targets = [];
    current = null;
    replacement = undefined;
  }
  live = update.closed ? undefined : update;
  if (live?.html) {
    replacement = live.html;
    if (current) {
      attach(current);
      return;
    }
  }
  paint(targets, live);
  document.dispatchEvent(new Event('trauma-change'));
}

export function bindTraumaDoll(node: HTMLElement) {
  const doll = node.querySelector<HTMLElement>('.TraumaDoll');
  if (!doll) {
    return;
  }
  attach(doll);
}

function attach(original: HTMLElement) {
  let doll = original;
  if (replacement && live && original.dataset.traumaCard === live.card) {
    const template = document.createElement('template');
    template.innerHTML = replacement;
    const next = template.content.querySelector<HTMLElement>('.TraumaDoll');
    if (next && next.dataset.traumaCard === live.card) {
      original.replaceWith(next);
      doll = next;
    }
  }
  for (const sign of doll.querySelectorAll<HTMLElement>(
    '.TraumaDoll__icon[title], .TraumaDoll__point[title]',
  )) {
    sign.dataset.traumaInfo = sign.title;
    sign.setAttribute('aria-label', sign.title);
    sign.removeAttribute('title');
  }
  const links = Array.from(
    doll.querySelectorAll<HTMLAnchorElement>('a.TraumaDoll__icon[href]'),
  );
  if (!live || doll.dataset.traumaCard !== live.card) {
    paint(links);
    return;
  }
  paint(targets);
  current = doll;
  targets = links;
  paint(targets, live);
  document.dispatchEvent(new Event('trauma-change'));
}
