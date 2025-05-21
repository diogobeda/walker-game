import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["tile"];

  connect() {
    this.handleTileClick = this.handleTileClick.bind(this);
  }

  enableTileSelector(callback) {
    this.element.classList.add("board__tile-selector-enabled");
    this.tileClickedCallback = callback;
    this.tileTargets.forEach((tile) => {
      tile.addEventListener("click", this.handleTileClick);
    });
  }

  disableTileSelector() {
    this.element.classList.remove("board__tile-selector-enabled");
    this.tileTargets.forEach((tile) => {
      tile.removeEventListener("click", this.handleTileClick);
    });
    this.tileClickedCallback = null;
  }

  handleTileClick(event) {
    const tile = event.currentTarget;
    this.element.classList.remove("board__tile-selector-enabled");
    this.tileTargets.forEach((t) => {
      t.removeEventListener("click", this.handleTileClick);
    });
    this.tileClickedCallback(tile);
    this.tileClickedCallback = null;
  }
}
