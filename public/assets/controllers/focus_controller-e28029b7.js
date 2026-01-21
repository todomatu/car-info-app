import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["card", "overlay"]

  connect() {
    // イニシャライズ時にオーバーレイを作成（まだない場合）
    if (!this.hasOverlayTarget) {
      this.createOverlay()
    }
  }

  createOverlay() {
    const overlay = document.createElement('div')
    overlay.className = 'dimmed-overlay'
    overlay.dataset.focusTarget = 'overlay'
    document.body.appendChild(overlay)
  }

  focus(event) {
    const card = event.currentTarget
    if (this.hasOverlayTarget) {
      this.overlayTarget.classList.add("active")
    }
    card.classList.add("focused-item")
  }

  unfocus(event) {
    const card = event.currentTarget
    if (this.hasOverlayTarget) {
      this.overlayTarget.classList.remove("active")
    }
    card.classList.remove("focused-item")
  }
}
