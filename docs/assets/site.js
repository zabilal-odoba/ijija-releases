// ijija site: install tabs, copy buttons, entrances, and the live reading plan.
(() => {
  const $ = (s, r = document) => r.querySelector(s)
  const $$ = (s, r = document) => [...r.querySelectorAll(s)]
  const reduced = matchMedia('(prefers-reduced-motion: reduce)').matches

  // Install tabs: macOS and Linux, or Windows. Arrow keys move between them.
  for (const box of $$('[data-install]')) {
    const tabs = $$('[role="tab"]', box)
    const pick = (t, focus) => {
      for (const o of tabs) {
        const on = o === t
        o.setAttribute('aria-selected', on)
        o.tabIndex = on ? 0 : -1
        document.getElementById(o.getAttribute('aria-controls')).hidden = !on
      }
      if (focus) t.focus()
    }
    tabs.forEach((t, i) => {
      t.addEventListener('click', () => pick(t))
      t.addEventListener('keydown', (e) => {
        if (e.key === 'ArrowRight' || e.key === 'ArrowLeft') {
          e.preventDefault()
          pick(tabs[(i + (e.key === 'ArrowRight' ? 1 : tabs.length - 1)) % tabs.length], true)
        }
      })
    })
    if (/Win/.test(navigator.platform || navigator.userAgent)) pick(tabs[1])
  }

  // Copy buttons copy the command beside them.
  for (const b of $$('[data-copy]')) {
    b.addEventListener('click', async () => {
      const text = b.parentElement.querySelector('code').textContent
      try {
        await navigator.clipboard.writeText(text)
        b.textContent = 'Copied'
      } catch {
        const r = document.createRange()
        r.selectNodeContents(b.parentElement.querySelector('code'))
        getSelection().removeAllRanges(); getSelection().addRange(r)
        b.textContent = 'Selected'
      }
      b.classList.add('done')
      setTimeout(() => { b.textContent = 'Copy'; b.classList.remove('done') }, 1600)
    })
  }

  // Entrances: each part rises once as its section comes in.
  const rises = $$('.rise')
  if (reduced || !('IntersectionObserver' in window)) rises.forEach((el) => el.classList.add('in'))
  else {
    const io = new IntersectionObserver((es) => {
      for (const e of es) if (e.isIntersecting) { e.target.classList.add('in'); io.unobserve(e.target) }
    }, { rootMargin: '0px 0px -8% 0px', threshold: 0.08 })
    rises.forEach((el) => io.observe(el))
  }

  // The hero picture settles as you scroll past it.
  const shot = $('.shot img')
  if (shot && !reduced) {
    let ticking = false
    const move = () => {
      ticking = false
      const r = shot.getBoundingClientRect()
      const p = Math.min(1, Math.max(0, -r.top / (r.height || 1) + 0.5))
      shot.style.transform = `scale(${1.04 - 0.04 * p})`
    }
    addEventListener('scroll', () => { if (!ticking) { ticking = true; requestAnimationFrame(move) } }, { passive: true })
    move()
  }

  // The reading plan: a real plan, stepped group by group and hunk by hunk.
  const reader = $('[data-reader]')
  if (!reader) return
  const pane = $('[data-pane]', reader)
  const buttons = $$('[data-g]', reader)
  let plan = null, g = 0, u = 0

  const el = (tag, cls, text) => {
    const n = document.createElement(tag)
    if (cls) n.className = cls
    if (text != null) n.textContent = text
    return n
  }

  function render() {
    const grp = plan.groups[g]
    buttons.forEach((b, i) => { if (i === g) b.setAttribute('aria-current', 'step'); else b.removeAttribute('aria-current') })
    pane.replaceChildren()

    const meta = el('div', 'meta')
    const tier = el('span', 'tier')
    tier.append(el('span', `dot t-${grp.tier}`), `${grp.tier} risk`)
    tier.firstChild.setAttribute('aria-hidden', 'true')
    const n = grp.units.length
    meta.append(tier, el('span', null, `Group ${g + 1} of ${plan.groups.length} · ${grp.role} · ${n} ${n === 1 ? 'hunk' : 'hunks'} · +${grp.added} −${grp.deleted}`))
    pane.append(meta, el('h3', null, grp.title))

    const why = el('p', 'why')
    if (grp.reasons.length) {
      why.append(el('b', null, `Why ${grp.tier}: `), grp.reasons.join('; ') + '.')
    } else {
      why.append(el('b', null, `${grp.tier}: `), 'nothing in this group raised the risk.')
    }
    pane.append(why)

    if (n > 1) {
      const list = el('ul', 'units')
      list.setAttribute('aria-label', 'Hunks in this group')
      grp.units.forEach((x, i) => {
        const li = el('li')
        const b = el('button')
        b.type = 'button'
        b.setAttribute('aria-pressed', i === u)
        b.append(el('span', 'p', x.path), el('span', 'r', `+${x.added} −${x.deleted}`))
        b.addEventListener('click', () => { u = i; render() })
        li.append(b)
        list.append(li)
      })
      pane.append(list)
    }

    const x = grp.units[u]
    const pre = el('pre', 'hunk')
    pre.tabIndex = 0
    pre.setAttribute('aria-label', `${x.path}, ${x.head}`)
    pre.append(el('span', 'h', `${x.path}  ${x.head}  · ${x.tag}`))
    for (const l of x.lines) pre.append(el('span', l[0] === '+' ? 'a' : l[0] === '-' ? 'd' : '', l || ' '))
    if (x.more) pre.append(el('span', 'more', `… ${x.more} more lines`))
    pane.append(pre)

    const steps = el('div', 'steps')
    const prev = el('button', 'btn quiet', 'Previous group')
    const next = el('button', 'btn', g === plan.groups.length - 1 ? 'Start again' : 'Next group')
    prev.type = next.type = 'button'
    prev.disabled = g === 0
    prev.addEventListener('click', () => go(g - 1))
    next.addEventListener('click', () => go(g === plan.groups.length - 1 ? 0 : g + 1))
    const hint = el('span', 'soft')
    hint.style.fontSize = '14px'
    hint.style.color = 'var(--on-ink-soft)'
    hint.append('or ', el('kbd', null, 'J'), ' ', el('kbd', null, 'K'), ' for groups, ', el('kbd', null, 'j'), ' ', el('kbd', null, 'k'), ' for hunks')
    steps.append(prev, next, hint)
    pane.append(steps)
  }

  function go(i) {
    if (!plan) return
    g = Math.max(0, Math.min(plan.groups.length - 1, i))
    u = 0
    render()
  }

  buttons.forEach((b, i) => b.addEventListener('click', () => go(i)))

  // The keys work while the reader is on screen, as they do in ijija.
  let visible = false
  new IntersectionObserver((es) => { visible = es[0].isIntersecting }, { threshold: 0.35 }).observe(reader)
  addEventListener('keydown', (e) => {
    if (!visible || !plan || e.metaKey || e.ctrlKey || e.altKey) return
    if (/^(INPUT|TEXTAREA|SELECT)$/.test(document.activeElement?.tagName)) return
    const grp = plan.groups[g]
    if (e.key === 'J') go(g + 1)
    else if (e.key === 'K') go(g - 1)
    else if (e.key === 'j') { if (u < grp.units.length - 1) { u++; render() } else go(g + 1) }
    else if (e.key === 'k') { if (u > 0) { u--; render() } else if (g > 0) { go(g - 1); u = plan.groups[g].units.length - 1; render() } }
    else return
    e.preventDefault()
  })

  fetch('assets/plan.json').then((r) => r.json()).then((p) => { plan = p; render() }).catch(() => {})
})()
