module element;

import raylib;
import raylib_defs;
import colors;
import std.json;
import std.format;

abstract class Element {
  Vector2 pos;
  bool selected = false;
  bool draggable = false;
  bool resizable = false;
  bool repositionable = false;
  bool selectable = false;
  bool hovered = false;
  float maxWidth = -1;
  float borderWidth = 5;
  float borderPadding = 10;
  Color colorBorder = ELEMENT_SELECTED;

  this(Vector2 pos, bool selected) {
    this.pos = pos;
    this.selected = selected;
  }

  void draw() {
    this.elementDraw();
    if (this.selectable && this.selected) {
      this.onSelection();
    }
    this.reset();
  }

  void elementDraw() const;
  Vector2 size() const;

  void onClick() const {
  }

  void onHover() {
    this.hovered = true;
  }

  void onReposition(Vector2 newPos) {
    if (this.repositionable) {
      this.pos = newPos;
    }
  }

  void onResize(Vector2 newDimen) {
    if (this.resizable) {
      this.maxWidth = newDimen.x;
    }
  }

  void reset() {
    this.hovered = false;
  }

  JSONValue serialize() const {
    return parseJSON(format(`{"type": "%s", "pos": [%d, %d]}`, typeid(this),
        cast(int) this.pos.x, cast(int) this.pos.y));
  }

  void onSelection() const {
    DrawRectangleLinesEx(Rectangle(this.pos.x - this.borderPadding,
        this.pos.y - this.borderPadding, this.size.x + 2 * this.borderPadding,
        this.size.y + 2 * this.borderPadding), this.borderWidth, this.colorBorder);
  }
}

class TextElement : Element {
  char[] text;
  int fontSize;

  this(Vector2 pos, bool selected, char[] text, int fontSize) {
    super(pos, selected);
    this.text = text;
    this.fontSize = fontSize;
    this.draggable = true;
    this.repositionable = true;
    this.selectable = true;
  }

  override void elementDraw() const {
    Color color = (this.selected) ? ELEMENT_SELECTED : BLACK;
    DrawText((this.text ~ '\0').ptr, cast(int) this.pos.x,
        cast(int) this.pos.y, this.fontSize, color);
  }

  override Vector2 size() const {
    float width = (this.maxWidth != -1 && this.resizable) ? this.maxWidth
      : MeasureText(this.text.ptr, this.fontSize);
    return Vector2(width, this.fontSize);
  }

  override JSONValue serialize() const {
    return parseJSON(
        format(`{"type": "%s", "pos": [%d, %d], "text": "%s", "font-size": %d}`,
        typeid(this), cast(int) this.pos.x, cast(int) this.pos.y, this.text, this
        .fontSize));
  }
}

class ButtonElement : TextElement {
  Color colorFg = WHITE;
  Color colorBg = BUTTON_BG;
  Color colorBorder = BUTTON_BG;
  Color colorFgOnHover = PRIMARY_ACCENT;
  Color colorBgOnHover = BUTTON_BG;
  Color colorBorderOnHover = PRIMARY_ACCENT;
  float horizontalPadding = 15;
  float verticalPadding = 10;
  void function() actionOnClick;

  this(Vector2 pos, float maxWidth, char[] text, int fontSize, void function() actionOnClick) {
    super(pos, false, text, fontSize);
    this.actionOnClick = actionOnClick;
    this.resizable = true;
    this.maxWidth = maxWidth;
  }

  override Vector2 size() const {
    assert(this.resizable && this.maxWidth != -1);
    return Vector2(this.maxWidth, this.fontSize + 2 * this.verticalPadding);
  }

  override void onClick() const {
    this.actionOnClick();
  }

  override void elementDraw() const {
    DrawRectangleV(this.pos, this.size(), (this.hovered) ? this.colorBgOnHover : this
        .colorBg);
    DrawText(text.ptr, cast(int)(this.pos.x + this.horizontalPadding),
        cast(int)(this.pos.y + this.verticalPadding), this.fontSize,
        (this.hovered) ? this.colorFgOnHover : this.colorFg);
    DrawRectangleLinesEx(Rectangle(this.pos.x, this.pos.y, this.size.x,
        this.size.y), this.borderWidth, (this.hovered) ? this.colorBorderOnHover : this
        .colorBorder);
  }
}
