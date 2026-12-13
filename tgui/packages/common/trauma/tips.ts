// Shared by the chat panel and the in-game scanners. Only the hovered site
// needs a tooltip, even when the chat history contains many examinations.
let installed = false;
export function setupTraumaTips() {
  if (installed || typeof document === 'undefined') {
    return;
  }
  installed = true;
  let anchor: HTMLElement | null = null;
  let tip: HTMLElement | undefined;
  const clear = () => {
    tip?.remove();
    anchor = null;
  };
  function render() {
    if (!anchor?.isConnected) {
      clear();
      return;
    }
    const label = anchor.dataset.traumaInfo;
    if (!label) return;
    tip ??= document.createElement('div');
    tip.className = 'TraumaTip';
    tip.setAttribute('role', 'tooltip');
    tip.replaceChildren();
    const [heading, ...lines] = label.split(' · ');
    const title = document.createElement('strong');
    title.textContent = heading;
    tip.append(title);
    for (const text of lines) {
      const row = document.createElement('div');
      row.textContent = text;
      tip.append(row);
    }
    if (!tip.isConnected) document.body.append(tip);
    const rect = anchor.getBoundingClientRect();
    const x = Math.min(innerWidth - tip.offsetWidth - 6, Math.max(6, rect.left + rect.width / 2 - tip.offsetWidth / 2));
    const y = rect.top > tip.offsetHeight + 12 ? rect.top - tip.offsetHeight - 8 : rect.bottom + 8;
    tip.style.left = `${Math.max(4, x)}px`;
    tip.style.top = `${Math.max(4, Math.min(innerHeight - tip.offsetHeight - 4, y))}px`;
  }
  function show(event: Event) {
    const target = event.target;
    if (!(target instanceof Element)) return;
    const next = target.closest<HTMLElement>('[data-trauma-info]');
    if (!next || next === anchor) return;
    anchor = next;
    render();
  }
  document.addEventListener('pointerover', show);
  document.addEventListener('focusin', show);
  document.addEventListener('pointerout', (event) => {
    if (!(event.relatedTarget instanceof Node) || !anchor?.contains(event.relatedTarget)) {
      clear();
    }
  });
  document.addEventListener('focusout', clear);
  document.addEventListener('scroll', clear, true);
  window.addEventListener('blur', clear);
  document.addEventListener('trauma-change', render);
}
