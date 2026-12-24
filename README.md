# nfd.c3l

Unofficial [C3](https://c3-lang.org/) bindings for [nativefiledialog-extended](https://github.com/btzy/nativefiledialog-extended), a library that opens the native open, save and pick folder dialogs on Windows, Linux and macOS.

All the dialog code is the work of others:

- [nativefiledialog-extended](https://github.com/btzy/nativefiledialog-extended) by Bernard Teo and contributors
- [Native File Dialog](https://github.com/mlabbe/nativefiledialog) by Michael Labbe and contributors, the library that nativefiledialog-extended is based on

This project only adds the C3 bindings and the builds. It is not affiliated with the original authors.

## Install

1. Download `nfd.c3l` from the [releases](https://github.com/dalibor-osu/nfd.c3l/releases) and put it in the library folder of your project, for example `lib`.
2. Add it to `project.json`:

```json
"dependency-search-paths": ["lib"],
"dependencies": ["nfd"]
```

A clone of this repository doesn't contain the native libraries. If you use a clone, build them first (see [Build](#build)).

Made for C3 0.8.7.

## Usage

```c3
import nfd;
import std::io;

fn int main() {
    if (catch nfd::init()) {
        io::printfn("Failed to initialize: %s", nfd::getError());
        return 1;
    }
    defer nfd::quit();

    String? path = nfd::openFile(mem, filters: { { "Images", "png,jpg" }, { "Text files", "txt" } });
    if (catch reason = path) {
        if (reason == nfd::CANCELLED) return 0;
        io::printfn("Failed to open the dialog: %s", nfd::getError());
        return 1;
    }
    defer path.free(mem);

    io::printn(path);
    return 0;
}
```

| Function | Returns |
|---|---|
| `openFile` | `String?` |
| `openFiles` | `String[]?` |
| `saveFile` | `String?` |
| `pickFolder` | `String?` |
| `pickFolders` | `String[]?` |

- The first argument is the allocator for the result. Free a `String[]` with `nfd::freePaths`.
- Everything else is optional and can be passed by name: `filters` (files only), `defaultPath`, `defaultName` (save only), `parent`, `title`, `acceptLabel` and `cancelLabel`.
- A dialog returns `nfd::CANCELLED` when the user cancels or closes it and `nfd::FAILED` on an error. `nfd::getError()` has the details.
- The C functions are in `nfd::raw`, for example `raw::openDialogU8With` for `NFD_OpenDialogU8_With`.

See [example](example/src/main.c3) for all the dialogs. After building the library, run it with `c3c run` in the `example` folder.

### Parent window

Pass a native window handle as `parent` to keep the dialog above your window:

```c3
nfd::WindowHandle parent = { WINDOWS, hwnd };
String? path = nfd::openFile(mem, parent: parent);
```

| Platform | Value |
|---|---|
| Windows | `{ WINDOWS, hwnd }` |
| macOS | `{ COCOA, nsWindow }` |
| Linux (X11) | `{ X11, (void*)(uptr)windowId }` |

`X11` takes the window ID itself, not a pointer to it. It has no effect under XWayland. The included Linux library doesn't support Wayland windows.

### Threads

Dialogs block the thread that opens them. Open only one at a time.

Call `init` on the thread that opens the dialogs, after you initialize your window library, and call `quit` on the same thread. If that isn't the main thread, wrap the calls in `@pool_init(mem, 64 * 1024) { ... };`, because C3 creates the temp allocator only for the main thread.

- **Windows:** any thread works. If you pass a parent window, the thread that owns it must keep handling its messages, otherwise the dialog doesn't open.
- **Linux:** any thread works.
- **macOS:** use the main thread only.

## Platforms

| Target | Needs | Status |
|---|---|---|
| windows-x64 | | Tested |
| linux-x64 | `libdbus-1`, `xdg-desktop-portal` with FileChooser version 3 or newer | Tested in WSL |
| macos-x64, macos-aarch64 | macOS 11 or newer | Not tested |
| windows-aarch64 | | Not tested |
| linux-aarch64 | Same as linux-x64 | Not tested |

- **Windows:** `defaultPath` is used only if there is no recently used folder, and it must be absolute.
- **macOS:** filters for custom file extensions may need the type declared in your app's `Info.plist`.

More details are in the [nativefiledialog-extended README](https://github.com/btzy/nativefiledialog-extended#readme).

## Build

```
git clone --recurse-submodules --shallow-submodules https://github.com/dalibor-osu/nfd.c3l.git
```

- **Windows:** `scripts\build-windows.bat` (or `scripts\build-windows.bat ARM64`). Needs Visual Studio with C++ and CMake.
- **Linux and macOS:** `scripts/build-unix.sh`. Linux needs a C++ compiler, `pkg-config` and the D-Bus development files.

The result goes to `libs`.

## Versions

A release is named after the nativefiledialog-extended version it contains, plus the release number of these bindings. `v1.4.1-2` is the second release for nativefiledialog-extended 1.4.1.

## License

The bindings are under the [zlib license](LICENSE). nativefiledialog-extended is under [its own zlib license](LICENSE-nativefiledialog-extended).
