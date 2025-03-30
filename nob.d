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
import std.path;
import std.array : array;
import std.algorithm.iteration : map, filter;
import core.stdc.stdlib : exit;

bool executeInst(scope const(char[])[] args) {
  writeln("[exec]  ", args);
  return wait(spawnProcess(args)) == 0;
}

string[] lsInst(string dirpath, bool join = false) {
  assert(exists(dirpath) && isDir(dirpath));
  writeln("[ls]    ", dirpath);
  return dirEntries(dirpath, SpanMode.shallow).map!((return a) => (join)
      ? buildPath(dirpath, baseName(a.name)) : baseName(a.name)).array;
}

void renameInst(string from, string to) {
  writeln(format("[mv]    %s -> %s", from, to));
  rename(from, to);
}

void removeInst(string path) {
  writeln(format("[rm]    %s", path));
  remove(path);
}

bool needsRebuilding(string outPath, string[] inPaths) {
  import std.datetime : SysTime;

  SysTime outModificationTime = timeLastModified(outPath);
  foreach (string inPath; inPaths) {
    SysTime inModificationTime = timeLastModified(inPath);
    if (outModificationTime < inModificationTime) {
      return true;
    }
  }
  return false;
}

void goRebuildYourself(string[] args, string sourcePath = __FILE__) {
  string binaryPath = args[0];
  if (!needsRebuilding(binaryPath, [sourcePath])) {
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

  if (!exists("main") || needsRebuilding("main", lsInst("source", true))) {
    flag = executeInst([
      "dmd", "-I=./source/", "-i", "./source/main.d",
      "raylib-5.5_linux_amd64/include/raylib.c", "-O",
      "-L=-Lraylib-5.5_linux_amd64/lib", "-L=-l:libraylib.a"
    ]);
  }

  if (flag && exists("main")) {
    executeInst(["./main"]);
  }
  return 0;
}
