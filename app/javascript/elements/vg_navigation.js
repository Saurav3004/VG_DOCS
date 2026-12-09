// Presentation-only navigation. No request interception, data mutations, or
// editor/signing hooks. Turbo cache cleanup preserves the original page state.
export default class extends HTMLElement {
  connectedCallback () {
    this.sidebar = this.querySelector('#vg-sidebar')
    this.toggle = this.querySelector('[data-vg-nav-toggle]')
    this.backdrop = this.querySelector('.vg-navigation__backdrop')
    this.workspace = this.querySelector('[data-vg-nav-content]')
    if (!this.sidebar || !this.toggle || !this.backdrop || !this.workspace) return

    this.desktop = window.matchMedia('(min-width: 1024px)')
    this.dataset.enhanced = 'true'
    this.addEventListener('click', this.onClick)
    this.addEventListener('keydown', this.onKeyDown)
    this.addEventListener('keyup', this.onKeyUp)
    document.addEventListener('turbo:before-cache', this.onBeforeCache)
    document.addEventListener('turbo:morph', this.onMorph)
    this.desktop.addEventListener('change', this.onBreakpointChange)
    this.close(false)
  }

  disconnectedCallback () {
    this.close(false)
    this.removeEventListener('click', this.onClick)
    this.removeEventListener('keydown', this.onKeyDown)
    this.removeEventListener('keyup', this.onKeyUp)
    document.removeEventListener('turbo:before-cache', this.onBeforeCache)
    document.removeEventListener('turbo:morph', this.onMorph)
    this.desktop?.removeEventListener('change', this.onBreakpointChange)
  }

  onClick = (event) => {
    // Safari does not always focus a clicked button. Preserve DaisyUI's existing
    // focus-based profile dropdown behavior across pointer and keyboard input.
    event.target.closest('.vg-profile__toggle')?.focus()
    if (event.target.closest('[data-vg-nav-toggle]')) {
      this.dataset.open === 'true' ? this.close() : this.open()
    } else if (event.target.closest('[data-vg-nav-close]')) {
      this.close()
    } else if (event.target.closest('#vg-sidebar a[href]')) {
      this.close(false)
    }
  }

  onKeyDown = (event) => {
    if (this.dataset.open !== 'true') return
    if (event.key === 'Escape') {
      event.preventDefault()
      event.stopPropagation()
      this.closedByEscape = true
      this.close()
    } else if (event.key === 'Tab') {
      const focusable = this.focusableItems()
      const first = focusable[0]
      const last = focusable[focusable.length - 1]
      if (!first) return
      if (event.shiftKey && document.activeElement === first) {
        event.preventDefault()
        last.focus()
      } else if (!event.shiftKey && document.activeElement === last) {
        event.preventDefault()
        first.focus()
      }
    }
  }

  onKeyUp = (event) => {
    // The application's existing document-level Escape handler blurs focus.
    // Keep restored focus on the drawer toggle without changing that handler.
    if (event.key === 'Escape' && this.closedByEscape) {
      event.stopPropagation()
      this.closedByEscape = false
    }
  }

  onBeforeCache = () => this.close(false)
  onBreakpointChange = () => this.close(false)
  onMorph = () => {
    const hadWorkspaceLock = this.workspaceLocked
    const workspaceWasInert = this.workspaceWasInert
    this.close(false)
    this.sidebar = this.querySelector('#vg-sidebar')
    this.toggle = this.querySelector('[data-vg-nav-toggle]')
    this.backdrop = this.querySelector('.vg-navigation__backdrop')
    this.workspace = this.querySelector('[data-vg-nav-content]')
    if (hadWorkspaceLock && this.workspace) this.workspace.inert = workspaceWasInert || false
    this.close(false)
  }

  focusableItems () {
    return [...this.sidebar.querySelectorAll('a[href], button:not(:disabled), [tabindex]:not([tabindex="-1"])')]
      .filter((element) => element.getClientRects().length > 0)
  }

  open () {
    if (this.desktop.matches || this.dataset.open === 'true') return
    this.previousFocus = document.activeElement
    this.workspaceWasInert = this.workspace.inert
    this.workspaceLocked = true
    this.dataset.open = 'true'
    this.sidebar.inert = false
    this.sidebar.setAttribute('role', 'dialog')
    this.sidebar.setAttribute('aria-modal', 'true')
    this.workspace.inert = true
    this.backdrop.hidden = false
    this.toggle.setAttribute('aria-expanded', 'true')
    document.documentElement.classList.add('vg-navigation-open')
    this.focusableItems()[0]?.focus()
  }

  close (restoreFocus = true) {
    if (!this.sidebar || !this.workspace) return
    const wasOpen = this.dataset.open === 'true' || this.workspaceLocked
    this.dataset.open = 'false'
    this.sidebar.inert = !this.desktop?.matches
    this.sidebar.removeAttribute('role')
    this.sidebar.removeAttribute('aria-modal')
    if (this.workspaceLocked) this.workspace.inert = this.workspaceWasInert || false
    this.workspaceLocked = false
    if (this.backdrop) this.backdrop.hidden = true
    this.toggle?.setAttribute('aria-expanded', 'false')
    document.documentElement.classList.remove('vg-navigation-open')
    if (restoreFocus && wasOpen && this.previousFocus?.isConnected) this.previousFocus.focus()
  }
}
