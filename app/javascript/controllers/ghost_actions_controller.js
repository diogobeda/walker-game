import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = [
    "hauntButton",
    "cancelHauntButton",
    "placeBombButton",
    "cancelPlaceBombButton",
    "action",
    "tile",
  ];
  static outlets = ["board"];

  haunt() {
    this.toggleHauntButtons();
    this.actionTarget.value = "haunt";
    this.enableTileSelector((tile) => {
      this.tileTarget.value = tile.id;

      this.toggleHauntButtons();
      console.log("Tile selected for haunting:", tile.id);
      this.element.requestSubmit();
    });
  }

  cancelHaunt() {
    this.toggleHauntButtons();
    this.actionTarget.value = "";
    this.tileTarget.value = "";
    this.boardOutlet.disableTileSelector();
  }

  toggleHauntButtons() {
    this.hauntButtonTarget.classList.toggle("hidden");
    this.cancelHauntButtonTarget.classList.toggle("hidden");
  }

  placeBomb() {
    this.togglePlaceBombButtons();
    this.actionTarget.value = "place_bomb";
    this.enableTileSelector((tile) => {
      this.tileTarget.value = tile.id;
      this.togglePlaceBombButtons();

      console.log("Tile selected for placing bomb:", tile.id);
      this.element.requestSubmit();
    });
  }

  cancelPlaceBomb() {
    this.togglePlaceBombButtons();
    this.actionTarget.value = "";
    this.tileTarget.value = "";
    this.boardOutlet.disableTileSelector();
  }

  togglePlaceBombButtons() {
    this.placeBombButtonTarget.classList.toggle("hidden");
    this.cancelPlaceBombButtonTarget.classList.toggle("hidden");
  }

  enableTileSelector(callback) {
    this.boardOutlet.enableTileSelector(callback);
  }
}
