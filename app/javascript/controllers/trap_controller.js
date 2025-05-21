import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static values = {
    tile: String,
  };

  connect() {
    this.place();
  }

  place() {
    this.reserveTile();

    const [_, tileX, tileY] = this.tileValue.split("-");
    this.element.style.setProperty("--trap-x", tileX);
    this.element.style.setProperty("--trap-y", tileY);
  }

  reserveTile() {
    const tile = document.getElementById(this.tileValue);
    tile.classList.add("board__tile--reserved", "board__tile--reserved-trap");
  }
}
