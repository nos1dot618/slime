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

bool recContains(Vector2 recPos, int recWidth, int recHeight, Vector2 pos) {
  return pos.x >= recPos.x && pos.x <= recPos.x + recWidth && pos.y >= recPos.y
    && pos.y <= recPos.y + recHeight;
}

Vector2 vec2sub(Vector2 vec1, Vector2 vec2) {
  return Vector2(vec1.x - vec2.x, vec1.y - vec2.y);
}

void main() {
  const int screenWidth = 800;
  const int screenHeight = 600;
  InitWindow(screenWidth, screenHeight, "Slideshow Maker");
  SetTargetFPS(60);

  // Append first slide
  slides ~= Slide();
  slides[0].elements ~= TextElement("Click to edit".dup, 32,
      Vector2(screenWidth / 2 - 100, screenHeight / 2), false);

  while (!WindowShouldClose()) {
    Slide* slide = &slides[currentSlideIndex];

    int key = GetCharPressed();
    while (key > 0) {
      if (key >= 32 && key <= 126) { // Printable characters
        slide.elements[currentElementIndex].text ~= cast(char) key;
      }
      key = GetCharPressed();
    }

    if (IsKeyPressed(KEY_BACKSPACE) && slide.elements[currentElementIndex].text
        .length > 0) {
      slide.elements[currentElementIndex].text.popBack();
    }

    // Handle mouse interaction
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

    // Add a new text element
    if (IsKeyPressed(KEY_ENTER)) {
      slide.elements ~= TextElement("New Text".dup, 32, Vector2(screenWidth / 2,
          screenHeight / 2), false);
      currentElementIndex = cast(int) slide.elements.length - 1;
    }

    // Move between text elements
    if (IsKeyPressed(KEY_TAB) && slide.elements.length > 0) {
      currentElementIndex = cast(int)((currentElementIndex + 1) % slide.elements
          .length);
    }

    // Adjust font size
    if (currentElementIndex != -1) {
      if (IsKeyPressed(KEY_EQUAL))
        slide.elements[currentElementIndex].fontSize += 2;
      if (IsKeyPressed(KEY_MINUS) && slide.elements[currentElementIndex].fontSize > 10)
        slide.elements[currentElementIndex].fontSize -= 2;
    }

    // Save slide
    if (IsKeyPressed(KEY_S)) {
      saveSlideImage();
    }

    BeginDrawing();
    ClearBackground(RAYWHITE);

    foreach (TextElement el; slide.elements) {
      Color color = (currentElementIndex != -1 && slide
          .elements[currentElementIndex].text == el.text) ? BLUE : BLACK;
      DrawText((el.text ~ '\0').ptr, cast(int) el.pos.x, cast(int) el.pos.y, el
          .fontSize, color);
    }

    // UI Instructions
    DrawText("[Type] Edit Text | [Enter] New Text", 10, screenHeight - 80, 20, GRAY);
    DrawText("[Mouse] Drag Text | [Tab] Switch Text", 10, screenHeight - 60, 20, GRAY);
    DrawText("[+/-] Font Size | [S] Save Slide", 10, screenHeight - 40, 20, GRAY);

    EndDrawing();
  }

  CloseWindow();
}

// Save slide as image
void saveSlideImage() {
  string filename = "slide_" ~ to!string(currentSlideIndex) ~ ".png";
  TakeScreenshot(toStringz(filename));
  writeln("Saved: ", filename);
}
