import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["rows", "template"]

  connect() {
    this.nextIndex ??= Date.now()
  }

  add() {
    const row = this.templateTarget.content.cloneNode(true)
    const index = String(this.nextIndex++)
    for (const field of row.querySelectorAll("[id], [name], [for]")) {
      for (const attribute of ["id", "name", "for"]) {
        const value = field.getAttribute(attribute)
        if (value?.includes("NEW_STOCK_ITEM")) {
          field.setAttribute(attribute, value.replaceAll("NEW_STOCK_ITEM", index))
        }
      }
    }

    const select = row.querySelector("select")
    this.rowsTarget.append(row)
    select.focus()
  }

  remove(event) {
    const row = event.currentTarget.closest("[data-nested-stock-row]")
    const destroy = row.querySelector("[data-destroy-stock-item]")
    if (destroy) {
      destroy.value = "1"
      for (const field of row.querySelectorAll("select, input[type=number]")) {
        field.disabled = true
      }
      row.hidden = true
    } else {
      row.remove()
    }
  }
}
