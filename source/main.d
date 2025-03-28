import raylib;
import raylib_defs;
import std.stdio;
import std.array;
import std.conv;
import std.string;

abstract class Element {
  Vector2 pos;
  bool selected = false;
  bool draggable = false;

  this(Vector2 pos, bool selected) {
    this.pos = pos;
    this.selected = selected;
  }

  void draw() const;
  Vector2 size() const;
  void onClick() const;
  void onHover() const;
}

class TextElement : Element {
  char[] text;
  int fontSize;

  this(Vector2 pos, bool selected, char[] text, int fontSize) {
    super(pos, selected);
    this.text = text;
    this.fontSize = fontSize;
    this.draggable = true;
  }

  override void draw() const {
    Color color = (this.selected) ? BLUE : BLACK;
    DrawText((this.text ~ '\0').ptr, cast(int) this.pos.x,
        cast(int) this.pos.y, this.fontSize, color);
  }

  override Vector2 size() const {
    return Vector2(MeasureText(this.text.ptr, this.fontSize), this.fontSize);
  }

  override void onClick() const {
  }

  override void onHover() const {
  }
}

class ButtonElement : TextElement {
  Color colorFg = BLACK;
  Color colorBg = LIGHTGRAY;
  Color colorBgOnHover = DARKGRAY;
  void function() actionOnClick;

  this(Vector2 pos, char[] text, int fontSize, void function() actionOnClick) {
    super(pos, false, text, fontSize);
    this.actionOnClick = actionOnClick;
  }

  override void onClick() const {
    this.actionOnClick();
  }

  override void onHover() const {
    DrawRectangleV(this.pos, this.size, this.colorBgOnHover);
    DrawText(text.ptr, cast(int)(this.pos.x + 10), cast(int)(this.pos.y + 10), 20,
        colorFg);
  }
}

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
}

Slide[] slides;
int currentSlideIndex = 0;
bool isDragging = false;
Vector2 offset;
const float sidebarWidthFactor = 0.2;

// Defaults
const int screenWidth = 1200;
const int screenHeight = 800;
const int minFontSize = 10;

bool recContains(Vector2 recPos, Vector2 recSize, Vector2 pos) {
  return pos.x >= recPos.x && pos.x <= recPos.x + recSize.x && pos.y >= recPos.y
    && pos.y <= recPos.y + recSize.y;
}

Vector2 vec2sub(Vector2 vec1, Vector2 vec2) {
  return Vector2(vec1.x - vec2.x, vec1.y - vec2.y);
}

bool Button(Rectangle bounds, string text) {
  Vector2 mousePos = GetMousePosition();
  bool hovered = CheckCollisionPointRec(mousePos, bounds);
  DrawRectangleRec(bounds, hovered ? DARKGRAY : LIGHTGRAY);
  DrawText(text.ptr, cast(int)(bounds.x + 10), cast(int)(bounds.y + 10), 20, BLACK);
  return hovered && IsMouseButtonPressed(MOUSE_LEFT_BUTTON);
}

void main() {
  SetConfigFlags(FLAG_WINDOW_RESIZABLE);
  InitWindow(screenWidth, screenHeight, "Slideshow Maker");
  SetTargetFPS(60);

  slides ~= Slide();
  slides[0].elements ~= new TextElement(Vector2(screenWidth / 2 - 100,
      screenHeight / 2), false, "Click to edit".dup, 32);

  Element[] sidebarElements;

  void newTextElement() {
    Slide* slide = &slides[currentSlideIndex];
    slide.elements ~= new TextElement(Vector2(screenWidth / 2, screenHeight / 2),
        false, "New Text".dup, 32);
    slide.updateSelection(cast(int) slide.elements.length - 1);
  }

  void toggleSelection() {
    Slide* slide = &slides[currentSlideIndex];
    if (slide.elements.length > 0) {
      slide.updateSelection(cast(int)((slide.selectedElementIndex + 1) % slide
          .elements.length));
    }
  }

  void increaseFontSize() {
    Slide* slide = &slides[currentSlideIndex];
    if (slide.isSelected()) {
      if (auto te = cast(TextElement*) slide.getSelectedElement()) {
        te.fontSize += 2;
      }
    }
  }

  void decreaseFontSize() {
    Slide* slide = &slides[currentSlideIndex];
    if (slide.isSelected()) {
      if (auto te = cast(TextElement*) slide.getSelectedElement()) {
        te.fontSize -= 2;
      }
    }
  }

  // sidebarElements ~= new ButtonElement(Vector2(screenDimen.x - sidebarWidth + 10,
  //     40), Vector2(200, 30), "New Text", &newTextElement);

  while (!WindowShouldClose()) {
    Slide* slide = &slides[currentSlideIndex];

    Vector2 screenDimen = Vector2(GetScreenWidth(), GetScreenHeight());
    Vector2 sidebarDimen = Vector2(screenDimen.x * sidebarWidthFactor, screenDimen
        .y);

    // Selected text element text updation
    int key = GetCharPressed();
    while (key > 0) {
      if (auto te = cast(TextElement*) slide.getSelectedElement()) {
        te.text ~= cast(char) key;
      }
      key = GetCharPressed();
    }
    if (IsKeyPressed(KEY_BACKSPACE) && slide.isSelected()) {
      if (auto te = cast(TextElement*) slide.getSelectedElement()) {
        if (te.text.length > 0) {
          te.text.popBack();
        }
      }
    }

    // Drag elements inside canvas
    Vector2 mousePos = GetMousePosition();
    if (IsMouseButtonPressed(MOUSE_LEFT_BUTTON)) {
      isDragging = false;
      foreach (ulong i, ref Element el; slide.elements) {
        if (recContains(el.pos, el.size, mousePos) && el.draggable) {
          slide.updateSelection(cast(int) i);
          isDragging = true;
          offset = vec2sub(mousePos, el.pos);
          break;
        }
      }
    }
    if (IsMouseButtonDown(MOUSE_LEFT_BUTTON) && isDragging) {
      slide.getSelectedElement().pos = vec2sub(mousePos, offset);
    }
    if (IsMouseButtonReleased(MOUSE_LEFT_BUTTON)) {
      isDragging = false;
    }

    // onHover and onClick
    foreach (ulong i, ref Element el; slide.elements) {
      if (recContains(el.pos, el.size, mousePos)) {
        bool hover = !IsMouseButtonPressed(MOUSE_LEFT_BUTTON);
        if (hover) {
          el.onHover();
        } else {
          el.onClick();
        }
      }
    }

    if (IsKeyPressed(KEY_ENTER)) {
      newTextElement();
    }
    if (IsKeyPressed(KEY_TAB)) {
      toggleSelection();
    }
    if (IsKeyPressed(KEY_EQUAL)) {
      increaseFontSize();
    }
    if (IsKeyPressed(KEY_MINUS)) {
      decreaseFontSize();
    }
    if (IsKeyPressed(KEY_S)) {
      saveSlideImage();
    }

    BeginDrawing();
    ClearBackground(RAYWHITE);

    DrawRectangleV(Vector2(screenDimen.x - sidebarDimen.x, 0), sidebarDimen, LIGHTGRAY);
    int sidebarWidth = cast(int) sidebarDimen.x;
    DrawText("Editing Options", cast(int) screenDimen.x - sidebarWidth + 10, 10, 20,
        BLACK);

    if (Button(Rectangle(cast(int) screenDimen.x - sidebarWidth + 10, 40, 200,
        30), "New Text Element")) {
      newTextElement();
    }

    if (Button(Rectangle(cast(int) screenDimen.x - sidebarWidth + 10, 80, 200, 30),
        "Switch Text")) {
      toggleSelection();
    }

    if (Button(Rectangle(cast(int) screenDimen.x - sidebarWidth + 10, 120, 200,
        30), "Increase Font Size")) {
      increaseFontSize();
    }

    if (Button(Rectangle(cast(int) screenDimen.x - sidebarWidth + 10, 160, 200,
        30), "Decrease Font Size")) {
      decreaseFontSize();
    }

    if (Button(Rectangle(cast(int) screenDimen.x - sidebarWidth + 10, 200, 200, 30),
        "Save Slide")) {
      saveSlideImage();
    }

    foreach (Element el; slide.elements) {
      el.draw();
    }

    EndDrawing();
  }

  CloseWindow();
}

void saveSlideImage() {
  string filename = "slide_" ~ to!string(currentSlideIndex) ~ ".png";
  TakeScreenshot(toStringz(filename));
  writeln("Saved: ", filename);
}
