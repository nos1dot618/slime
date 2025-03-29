import raylib;
import raylib_defs;
import elements;
import std.stdio;
import std.array;
import std.conv;
import std.string;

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
Vector2 screenDimen = Vector2(1200, 800);
const int minFontSize = 10;

bool recContains(Vector2 recPos, Vector2 recSize, Vector2 pos) {
  return pos.x >= recPos.x && pos.x <= recPos.x + recSize.x && pos.y >= recPos.y
    && pos.y <= recPos.y + recSize.y;
}

Vector2 vec2sub(Vector2 vec1, Vector2 vec2) {
  return Vector2(vec1.x - vec2.x, vec1.y - vec2.y);
}

bool vec2eq(Vector2 vec1, Vector2 vec2) {
  return vec1.x == vec2.x && vec1.y == vec2.y;
}

bool Button(Rectangle bounds, string text) {
  Vector2 mousePos = GetMousePosition();
  bool hovered = CheckCollisionPointRec(mousePos, bounds);
  DrawRectangleRec(bounds, hovered ? DARKGRAY : LIGHTGRAY);
  DrawText(text.ptr, cast(int)(bounds.x + 10), cast(int)(bounds.y + 10), 20, BLACK);
  return hovered && IsMouseButtonPressed(MOUSE_LEFT_BUTTON);
}

void newTextElement() {
  Slide* slide = &slides[currentSlideIndex];
  slide.elements ~= new TextElement(Vector2(screenDimen.x / 2, screenDimen.y / 2),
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

void main() {
  SetConfigFlags(FLAG_WINDOW_RESIZABLE);
  InitWindow(cast(int) screenDimen.x, cast(int) screenDimen.y, "Slideshow Maker");
  SetTargetFPS(60);

  slides ~= Slide();
  slides[0].elements ~= new TextElement(Vector2(screenDimen.x / 2 - 100,
      screenDimen.y / 2), false, "Click to edit".dup, 32);

  Element[] sidebarElements;
  bool sidebarElementsInitialized = false;
  sidebarElements ~= new ButtonElement(Vector2(0, 0), 0,
      "New Text Element".dup, 20, &newTextElement);
  sidebarElements ~= new ButtonElement(Vector2(0, 0), 0,
      "Toggle Selection".dup, 20, &toggleSelection);
  sidebarElements ~= new ButtonElement(Vector2(0, 0), 0,
      "Increase Fontsize".dup, 20, &increaseFontSize);
  sidebarElements ~= new ButtonElement(Vector2(0, 0), 0,
      "Decrease Fontsize".dup, 20, &decreaseFontSize);
  sidebarElements ~= new ButtonElement(Vector2(0, 0), 0,
      "Save Slide to .png".dup, 20, &saveSlideImage);

  while (!WindowShouldClose()) {
    Slide* slide = &slides[currentSlideIndex];

    Vector2 newScreenDimen = Vector2(GetScreenWidth(), GetScreenHeight());
    bool sidebarDimenChange = !vec2eq(screenDimen, newScreenDimen);
    screenDimen = newScreenDimen;
    Vector2 sidebarDimen = Vector2(screenDimen.x * sidebarWidthFactor, screenDimen
        .y);
    Vector2 sidebarPos = Vector2(screenDimen.x - sidebarDimen.x, 0);

    // Reposition sidebar elements
    if (sidebarDimenChange || !sidebarElementsInitialized) {
      float elementVerticalPositionSpacing = 40;
      foreach (ulong i, ref Element el; sidebarElements) {
        sidebarElements[i].onReposition(Vector2(sidebarPos.x, i * elementVerticalPositionSpacing));
        sidebarElements[i].onResize(sidebarDimen);
      }
      sidebarElementsInitialized = true;
    }

    // Resize sidebar elements upon screenDimen change
    if (sidebarDimenChange) {
      foreach (ref Element el; sidebarElements) {
        el.onResize(sidebarDimen);
      }
    }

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
    foreach (ulong i, ref Element el; sidebarElements) {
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
    foreach (Element el; sidebarElements) {
      el.draw();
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
