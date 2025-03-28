import raylib;
import raylib_defs;
import std.stdio;
import std.array;
import std.conv;
import std.string;

abstract class Element {
  Vector2 pos;
  bool selected = false;

  this(Vector2 pos, bool selected) {
    this.pos = pos;
    this.selected = selected;
  }

  void draw() const;
  Vector2 size() const;
}

class TextElement : Element {
  char[] text;
  int fontSize;

  this(Vector2 pos, bool selected, char[] text, int fontSize) {
    super(pos, selected);
    this.text = text;
    this.fontSize = fontSize;
  }

  override void draw() const {
    Color color = (this.selected) ? BLUE : BLACK;
    DrawText((this.text ~ '\0').ptr, cast(int) this.pos.x,
        cast(int) this.pos.y, this.fontSize, color);
  }

  override Vector2 size() const {
    return Vector2(MeasureText(this.text.ptr, this.fontSize), this.fontSize);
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

  while (!WindowShouldClose()) {
    Slide* slide = &slides[currentSlideIndex];

    Vector2 screenDimen = Vector2(GetScreenWidth(), GetScreenHeight());
    Vector2 sidebarDimen = Vector2(screenDimen.x * sidebarWidthFactor, screenDimen
        .y);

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

    Vector2 mousePos = GetMousePosition();
    if (IsMouseButtonPressed(MOUSE_LEFT_BUTTON)) {
      isDragging = false;
      foreach (ulong i, ref Element el; slide.elements) {
        if (recContains(el.pos, el.size, mousePos)) {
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

    if (IsKeyPressed(KEY_ENTER)) {
      slide.elements ~= new TextElement(Vector2(screenWidth / 2, screenHeight / 2),
          false, "New Text".dup, 32);
      slide.updateSelection(cast(int) slide.elements.length - 1);
    }

    if (IsKeyPressed(KEY_TAB) && slide.elements.length > 0) {
      slide.updateSelection(cast(int)((slide.selectedElementIndex + 1) % slide
          .elements.length));
    }

    if (IsKeyPressed(KEY_EQUAL) && slide.isSelected()) {
      if (auto te = cast(TextElement*) slide.getSelectedElement()) {
        te.fontSize += 2;
      }
    }

    if (IsKeyPressed(KEY_MINUS) && slide.isSelected()) {
      if (auto te = cast(TextElement*) slide.getSelectedElement()) {
        te.fontSize -= 2;
      }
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

    if (Button(Rectangle(cast(int) screenDimen.x - sidebarWidth + 10, 40, 200, 30),
        "New Text")) {
      slide.elements ~= new TextElement(Vector2(screenWidth / 2, screenHeight / 2),
          false, "New Text".dup, 32);
      slide.updateSelection(cast(int) slide.elements.length - 1);
    }

    if (Button(Rectangle(cast(int) screenDimen.x - sidebarWidth + 10, 80, 200, 30),
        "Switch Text")) {
      if (slide.elements.length > 0) {
        slide.updateSelection(cast(int)((slide.selectedElementIndex + 1) % slide
            .elements.length));
      }
    }

    if (Button(Rectangle(cast(int) screenDimen.x - sidebarWidth + 10, 120, 200, 30),
        "Increase Font")) {
      if (slide.isSelected()) {
        if (auto te = cast(TextElement*) slide.getSelectedElement()) {
          te.fontSize += 2;
        }
      }
    }

    if (Button(Rectangle(cast(int) screenDimen.x - sidebarWidth + 10, 160, 200, 30),
        "Decrease Font")) {
      if (slide.isSelected()) {
        if (auto te = cast(TextElement*) slide.getSelectedElement()) {
          te.fontSize -= 2;
        }
      }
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
