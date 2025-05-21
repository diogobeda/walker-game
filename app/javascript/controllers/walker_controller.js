import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static values = {
    tile: String,
  };

  tileValueChanged(_, oldValue) {
    if (!oldValue) {
      return;
    }

    this.walk();
  }

  walk() {
    this.element.classList.add("board__walker--walking");
    this.reserveTile();

    const [_, tileX, tileY] = this.tileValue.split("-");
    this.element.style.setProperty("--walker-x", tileX);
    this.element.style.setProperty("--walker-y", tileY);

    this.element.addEventListener(
      "transitionend",
      () => {
        this.element.classList.remove("board__walker--walking");
      },
      { once: true }
    );
  }

  reserveTile() {
    const reservedTile = document.querySelector(
      ".board__tile--reserved-walker"
    );
    if (reservedTile) {
      reservedTile.classList.remove(
        "board__tile--reserved",
        "board__tile--reserved-walker"
      );
    }

    const tile = document.getElementById(this.tileValue);
    tile.classList.add("board__tile--reserved", "board__tile--reserved-walker");
  }
}
