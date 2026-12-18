import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["product", "sku"]
  static values = { skus: Object }

  connect() {
    this.syncSku()
  }

  syncSku() {
    this.skuTarget.value = this.skusValue[this.productTarget.value] ?? ""
  }
}
