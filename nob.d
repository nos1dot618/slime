/*
An unofficial port of [nob.h - tsoding](https://github.com/tsoding/nob.h) to [D](https://dlang.org/), inspired by [tsoding's vod - 'Most underrated "C/C++ Killer"'](https://youtu.be/Gj5310KnUTQ?si=wcZOey1y34_YkEaR). I created this to use in my D projects, and future updates will be driven by my project needs.
> **Note:** This is not a full implementation/port of `nob.h`, just a minimal subset to get started.
All credits go to [tsoding](https://github.com/tsoding) for the original `nob.h`.

Available at <https://gitlab.com/ninthcircle/nob-d/-/raw/master/nob.d>
 */

module nob;

import std.stdio;
import std.process;
import std.file;
import std.format;
import std.datetime : SysTime;
import core.stdc.stdlib : exit;

bool executeInst(scope const(char[])[] args) {
  writeln("[X] ", args);
  return wait(spawnProcess(args)) == 0;
}

void renameInst(string from, string to) {
  writeln(format("[R] %s -> %s", from, to));
  rename(from, to);
}

void removeInst(string path) {
  writeln(format("[D] %s", path));
  remove(path);
}

bool needsRebuilding(string outPath, string inPath) {
  SysTime ignore;
  SysTime outModificationTime, inModificationTime;
  getTimes(outPath, ignore, outModificationTime);
  getTimes(inPath, ignore, inModificationTime);
  return outModificationTime < inModificationTime;
}

void goRebuildYourself(string[] args, string sourcePath = __FILE__) {
  string binaryPath = args[0];
  if (!needsRebuilding(binaryPath, sourcePath)) {
    return;
  }
  string oldBinaryPath = format("%s.old", binaryPath);
  renameInst(binaryPath, oldBinaryPath);
  if (!executeInst(["dmd", sourcePath, format("-of=%s", binaryPath)])) {
    renameInst(oldBinaryPath, binaryPath);
  }
  removeInst(oldBinaryPath);
  exit(!executeInst([binaryPath]));
}

int main(string[] args) {
  goRebuildYourself(args);
  bool flag = true;
  if (!exists("main") || needsRebuilding("main", "source/main.d")) {
    flag = executeInst([
      "dmd", "source/main.d", "source/raylib_defs.d",
      "source/elements.d", "raylib-5.5_linux_amd64/include/raylib.c",
      "-L=-Lraylib-5.5_linux_amd64/lib", "-L=-l:libraylib.a"
    ]);
  }
  if (flag && exists("main")) {
    executeInst(["./main"]);
  }
  return 0;
}
