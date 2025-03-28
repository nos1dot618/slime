/*
Raylib constants and definitions that are unavailable when linking with Raylib.
Available at <https://gitlab.com/-/snippets/4830050/raw/main/raylib_defs.d>
 */

module raylib_defs;

import raylib;

// Colors
// Reference <https://github.com/raysan5/raylib/blob/44f4400f5bd5314b3b131eaca0ed3c9669b404a5/src/raylib.h#L173-L201>
const Color LIGHTGRAY = Color(200, 200, 200, 255);
const Color GRAY = Color(130, 130, 130, 255);
const Color DARKGRAY = Color(80, 80, 80, 255);
const Color YELLOW = Color(253, 249, 0, 255);
const Color GOLD = Color(255, 203, 0, 255);
const Color ORANGE = Color(255, 161, 0, 255);
const Color PINK = Color(255, 109, 194, 255);
const Color RED = Color(230, 41, 55, 255);
const Color MAROON = Color(190, 33, 55, 255);
const Color GREEN = Color(0, 228, 48, 255);
const Color LIME = Color(0, 158, 47, 255);
const Color DARKGREEN = Color(0, 117, 44, 255);
const Color SKYBLUE = Color(102, 191, 255, 255);
const Color BLUE = Color(0, 121, 241, 255);
const Color DARKBLUE = Color(0, 82, 172, 255);
const Color PURPLE = Color(200, 122, 255, 255);
const Color VIOLET = Color(135, 60, 190, 255);
const Color DARKPURPLE = Color(112, 31, 126, 255);
const Color BEIGE = Color(211, 176, 131, 255);
const Color BROWN = Color(127, 106, 79, 255);
const Color DARKBROWN = Color(76, 63, 47, 255);
const Color WHITE = Color(255, 255, 255, 255);
const Color BLACK = Color(0, 0, 0, 255);
const Color BLANK = Color(0, 0, 0, 0);
const Color MAGENTA = Color(255, 0, 255, 255);
const Color RAYWHITE = Color(245, 245, 245, 255);

// Mouse Keys
// Reference <https://github.com/raysan5/raylib/blob/44f4400f5bd5314b3b131eaca0ed3c9669b404a5/src/raylib.h#L693-L696>
const int MOUSE_LEFT_BUTTON = MOUSE_BUTTON_LEFT;
const int MOUSE_RIGHT_BUTTON = MOUSE_BUTTON_RIGHT;
const int MOUSE_MIDDLE_BUTTON = MOUSE_BUTTON_MIDDLE;
