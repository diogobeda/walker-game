import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["action", "direction"];

  walk({ params }) {
    this.actionTarget.value = "walk";
    this.directionTarget.value = params.direction;
    this.element.requestSubmit();
  }

  pray() {
    this.actionTarget.value = "pray";
    this.directionTarget.value = "";
    this.element.requestSubmit();
  }

  disarmBomb() {
    this.actionTarget.value = "disarm_bomb";
    this.directionTarget.value = "";
    this.element.requestSubmit();
  }
}
