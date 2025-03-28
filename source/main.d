import raylib;
import raylib_defs;
import std.stdio;
import std.array;
import std.conv;
import std.string;

struct TextElement {
  char[] text;
  int fontSize;
  Vector2 pos;
  bool selected;
}

struct Slide {
  TextElement[] elements;
}

Slide[] slides;
int currentSlideIndex = 0;
int currentElementIndex = -1;
bool isDragging = false;
Vector2 offset;
const float sidebarWidthFactor = 0.2;

bool recContains(Vector2 recPos, int recWidth, int recHeight, Vector2 pos) {
  return pos.x >= recPos.x && pos.x <= recPos.x + recWidth && pos.y >= recPos.y
    && pos.y <= recPos.y + recHeight;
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
  // default settings
  const int screenWidth = 1200;
  const int screenHeight = 800;
  SetConfigFlags(FLAG_WINDOW_RESIZABLE);
  InitWindow(screenWidth, screenHeight, "Slideshow Maker");
  SetTargetFPS(60);

  slides ~= Slide();
  slides[0].elements ~= TextElement("Click to edit".dup, 32,
      Vector2(screenWidth / 2 - 100, screenHeight / 2), false);

  while (!WindowShouldClose()) {
    Slide* slide = &slides[currentSlideIndex];

    Vector2 screenDimen = Vector2(GetScreenWidth(), GetScreenHeight());
    Vector2 sidebarDimen = Vector2(screenDimen.x * sidebarWidthFactor, screenDimen
        .y);

    int key = GetCharPressed();
    while (key > 0) {
      if (key >= 32 && key <= 126) {
        slide.elements[currentElementIndex].text ~= cast(char) key;
      }
      key = GetCharPressed();
    }

    if (IsKeyPressed(KEY_BACKSPACE) && slide.elements[currentElementIndex].text
        .length > 0) {
      slide.elements[currentElementIndex].text.popBack();
    }

    Vector2 mousePos = GetMousePosition();
    if (IsMouseButtonPressed(MOUSE_LEFT_BUTTON)) {
      isDragging = false;
      foreach (ulong i, ref TextElement el; slide.elements) {
        int textWidth = MeasureText(el.text.ptr, el.fontSize);
        int textHeight = el.fontSize;

        if (recContains(el.pos, textWidth, textHeight, mousePos)) {
          currentElementIndex = cast(int) i;
          isDragging = true;
          offset = vec2sub(mousePos, el.pos);
          break;
        }
      }
    }

    if (IsMouseButtonDown(MOUSE_LEFT_BUTTON) && isDragging && currentElementIndex != -1) {
      slide.elements[currentElementIndex].pos = vec2sub(mousePos, offset);
    }

    if (IsMouseButtonReleased(MOUSE_LEFT_BUTTON)) {
      isDragging = false;
    }

    if (IsKeyPressed(KEY_ENTER)) {
      slide.elements ~= TextElement("New Text".dup, 32, Vector2(screenWidth / 2,
          screenHeight / 2), false);
      currentElementIndex = cast(int) slide.elements.length - 1;
    }

    if (IsKeyPressed(KEY_TAB) && slide.elements.length > 0) {
      currentElementIndex = cast(int)((currentElementIndex + 1) % slide.elements
          .length);
    }

    if (currentElementIndex != -1) {
      if (IsKeyPressed(KEY_EQUAL))
        slide.elements[currentElementIndex].fontSize += 2;
      if (IsKeyPressed(KEY_MINUS) && slide.elements[currentElementIndex].fontSize > 10)
        slide.elements[currentElementIndex].fontSize -= 2;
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
      slide.elements ~= TextElement("New Text".dup, 32,
          Vector2(cast(int) screenDimen.x / 2, screenHeight / 2), false);
      currentElementIndex = cast(int) slide.elements.length - 1;
    }

    if (Button(Rectangle(cast(int) screenDimen.x - sidebarWidth + 10, 80, 200, 30),
        "Switch Text")) {
      if (slide.elements.length > 0)
        currentElementIndex = cast(int)((currentElementIndex + 1) % slide
            .elements.length);
    }
    if (Button(Rectangle(cast(int) screenDimen.x - sidebarWidth + 10, 120, 200, 30),
        "Increase Font")) {
      if (currentElementIndex != -1)
        slide.elements[currentElementIndex].fontSize += 2;
    }
    if (Button(Rectangle(cast(int) screenDimen.x - sidebarWidth + 10, 160, 200, 30),
        "Decrease Font")) {
      if (currentElementIndex != -1 && slide.elements[currentElementIndex]
          .fontSize > 10)
        slide.elements[currentElementIndex].fontSize -= 2;
    }
    if (Button(Rectangle(cast(int) screenDimen.x - sidebarWidth + 10, 200, 200, 30),
        "Save Slide")) {
      saveSlideImage();
    }

    foreach (TextElement el; slide.elements) {
      Color color = (currentElementIndex != -1 && slide
          .elements[currentElementIndex].text == el.text) ? BLUE : BLACK;
      DrawText((el.text ~ '\0').ptr, cast(int) el.pos.x, cast(int) el.pos.y, el
          .fontSize, color);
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
