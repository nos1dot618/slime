module slide;

import element;
import std.json;
import std.format;

struct Slide {
  Element[] elements;
  int selectedElementIndex = -1;

  void updateSelection(int newElementIndex) {
    if (this.isSelected()) {
      this.elements[this.selectedElementIndex].selected = false;
    }
    this.elements[newElementIndex].selected = true;
    this.selectedElementIndex = newElementIndex;
  }

  Element* getSelectedElement() {
    return &this.elements[this.selectedElementIndex];
  }

  bool isSelected() const {
    return this.selectedElementIndex != -1;
  }

  JSONValue serialize() const {
    JSONValue jj = ["elements": ["ignore"]];
    JSONValue[] elementsList;
    foreach (const Element el; this.elements) {
      elementsList ~= el.serialize();
    }
    jj.object["elements"] = JSONValue(elementsList);
    return jj;
  }
}
