module nfd::raw;

const usz INTERFACE_VERSION = 2;

enum Result : CInt {
    ERROR,
    OKAY,
    CANCEL
}

enum WindowHandleType : usz {
    UNSET,
    WINDOWS,
    COCOA,
    X11,
    WAYLAND
}

struct WindowHandle {
    WindowHandleType type;
    void* handle;
}

struct FilterItemU8 {
    ZString name;
    ZString spec;
}

struct OpenDialogU8Args {
    FilterItemU8* filterList;
    CUInt filterCount;
    ZString defaultPath;
    WindowHandle parentWindow;
    ZString title;
    ZString acceptLabel;
    ZString cancelLabel;
}

struct SaveDialogU8Args {
    FilterItemU8* filterList;
    CUInt filterCount;
    ZString defaultPath;
    ZString defaultName;
    WindowHandle parentWindow;
    ZString title;
    ZString acceptLabel;
    ZString cancelLabel;
}

struct PickFolderU8Args {
    ZString defaultPath;
    WindowHandle parentWindow;
    ZString title;
    ZString acceptLabel;
    ZString cancelLabel;
}

alias PathSet = void*;
alias PathSetSize @feat(LINUX) = CUInt;
alias PathSetSize @feat(!LINUX) = CULong;

extern fn Result init() @cname("NFD_Init");
extern fn void quit() @cname("NFD_Quit");
extern fn ZString getError() @cname("NFD_GetError");
extern fn void clearError() @cname("NFD_ClearError");

extern fn void freePathN(NChar* filePath) @cname("NFD_FreePathN");
extern fn void freePathU8(char* filePath) @cname("NFD_FreePathU8");

extern fn Result openDialogN(NChar** outPath, FilterItemN* filterList, CUInt filterCount, NChar* defaultPath) @cname("NFD_OpenDialogN");
extern fn Result openDialogU8(char** outPath, FilterItemU8* filterList, CUInt filterCount, ZString defaultPath) @cname("NFD_OpenDialogU8");
extern fn Result openDialogNWithImpl(usz version, NChar** outPath, OpenDialogNArgs* args) @cname("NFD_OpenDialogN_With_Impl");
extern fn Result openDialogU8WithImpl(usz version, char** outPath, OpenDialogU8Args* args) @cname("NFD_OpenDialogU8_With_Impl");

extern fn Result openDialogMultipleN(PathSet* outPaths, FilterItemN* filterList, CUInt filterCount, NChar* defaultPath) @cname("NFD_OpenDialogMultipleN");
extern fn Result openDialogMultipleU8(PathSet* outPaths, FilterItemU8* filterList, CUInt filterCount, ZString defaultPath) @cname("NFD_OpenDialogMultipleU8");
extern fn Result openDialogMultipleNWithImpl(usz version, PathSet* outPaths, OpenDialogNArgs* args) @cname("NFD_OpenDialogMultipleN_With_Impl");
extern fn Result openDialogMultipleU8WithImpl(usz version, PathSet* outPaths, OpenDialogU8Args* args) @cname("NFD_OpenDialogMultipleU8_With_Impl");

extern fn Result saveDialogN(NChar** outPath, FilterItemN* filterList, CUInt filterCount, NChar* defaultPath, NChar* defaultName) @cname("NFD_SaveDialogN");
extern fn Result saveDialogU8(char** outPath, FilterItemU8* filterList, CUInt filterCount, ZString defaultPath, ZString defaultName) @cname("NFD_SaveDialogU8");
extern fn Result saveDialogNWithImpl(usz version, NChar** outPath, SaveDialogNArgs* args) @cname("NFD_SaveDialogN_With_Impl");
extern fn Result saveDialogU8WithImpl(usz version, char** outPath, SaveDialogU8Args* args) @cname("NFD_SaveDialogU8_With_Impl");

extern fn Result pickFolderN(NChar** outPath, NChar* defaultPath) @cname("NFD_PickFolderN");
extern fn Result pickFolderU8(char** outPath, ZString defaultPath) @cname("NFD_PickFolderU8");
extern fn Result pickFolderNWithImpl(usz version, NChar** outPath, PickFolderNArgs* args) @cname("NFD_PickFolderN_With_Impl");
extern fn Result pickFolderU8WithImpl(usz version, char** outPath, PickFolderU8Args* args) @cname("NFD_PickFolderU8_With_Impl");

extern fn Result pickFolderMultipleN(PathSet* outPaths, NChar* defaultPath) @cname("NFD_PickFolderMultipleN");
extern fn Result pickFolderMultipleU8(PathSet* outPaths, ZString defaultPath) @cname("NFD_PickFolderMultipleU8");
extern fn Result pickFolderMultipleNWithImpl(usz version, PathSet* outPaths, PickFolderNArgs* args) @cname("NFD_PickFolderMultipleN_With_Impl");
extern fn Result pickFolderMultipleU8WithImpl(usz version, PathSet* outPaths, PickFolderU8Args* args) @cname("NFD_PickFolderMultipleU8_With_Impl");

extern fn Result pathSetGetCount(PathSet pathSet, PathSetSize* count) @cname("NFD_PathSet_GetCount");
extern fn Result pathSetGetPathN(PathSet pathSet, PathSetSize index, NChar** outPath) @cname("NFD_PathSet_GetPathN");
extern fn Result pathSetGetPathU8(PathSet pathSet, PathSetSize index, char** outPath) @cname("NFD_PathSet_GetPathU8");
extern fn void pathSetFreePathN(NChar* filePath) @cname("NFD_PathSet_FreePathN");
extern fn void pathSetFreePathU8(char* filePath) @cname("NFD_PathSet_FreePathU8");
extern fn Result pathSetGetEnum(PathSet pathSet, PathSetEnum* outEnumerator) @cname("NFD_PathSet_GetEnum");
extern fn void pathSetFreeEnum(PathSetEnum* enumerator) @cname("NFD_PathSet_FreeEnum");
extern fn Result pathSetEnumNextN(PathSetEnum* enumerator, NChar** outPath) @cname("NFD_PathSet_EnumNextN");
extern fn Result pathSetEnumNextU8(PathSetEnum* enumerator, char** outPath) @cname("NFD_PathSet_EnumNextU8");
extern fn void pathSetFree(PathSet pathSet) @cname("NFD_PathSet_Free");

fn Result openDialogNWith(NChar** outPath, OpenDialogNArgs* args) => openDialogNWithImpl(INTERFACE_VERSION, outPath, args);
fn Result openDialogU8With(char** outPath, OpenDialogU8Args* args) => openDialogU8WithImpl(INTERFACE_VERSION, outPath, args);
fn Result openDialogMultipleNWith(PathSet* outPaths, OpenDialogNArgs* args) => openDialogMultipleNWithImpl(INTERFACE_VERSION, outPaths, args);
fn Result openDialogMultipleU8With(PathSet* outPaths, OpenDialogU8Args* args) => openDialogMultipleU8WithImpl(INTERFACE_VERSION, outPaths, args);
fn Result saveDialogNWith(NChar** outPath, SaveDialogNArgs* args) => saveDialogNWithImpl(INTERFACE_VERSION, outPath, args);
fn Result saveDialogU8With(char** outPath, SaveDialogU8Args* args) => saveDialogU8WithImpl(INTERFACE_VERSION, outPath, args);
fn Result pickFolderNWith(NChar** outPath, PickFolderNArgs* args) => pickFolderNWithImpl(INTERFACE_VERSION, outPath, args);
fn Result pickFolderU8With(char** outPath, PickFolderU8Args* args) => pickFolderU8WithImpl(INTERFACE_VERSION, outPath, args);
fn Result pickFolderMultipleNWith(PathSet* outPaths, PickFolderNArgs* args) => pickFolderMultipleNWithImpl(INTERFACE_VERSION, outPaths, args);
fn Result pickFolderMultipleU8With(PathSet* outPaths, PickFolderU8Args* args) => pickFolderMultipleU8WithImpl(INTERFACE_VERSION, outPaths, args);

module nfd::raw @feat(WIN32);

alias NChar = Char16;

struct FilterItemN {
    WString name;
    WString spec;
}

struct OpenDialogNArgs {
    FilterItemN* filterList;
    CUInt filterCount;
    WString defaultPath;
    WindowHandle parentWindow;
    WString title;
    WString acceptLabel;
    WString cancelLabel;
}

struct SaveDialogNArgs {
    FilterItemN* filterList;
    CUInt filterCount;
    WString defaultPath;
    WString defaultName;
    WindowHandle parentWindow;
    WString title;
    WString acceptLabel;
    WString cancelLabel;
}

struct PickFolderNArgs {
    WString defaultPath;
    WindowHandle parentWindow;
    WString title;
    WString acceptLabel;
    WString cancelLabel;
}

module nfd::raw @feat(!WIN32);

alias NChar = char;
alias FilterItemN = FilterItemU8;
alias OpenDialogNArgs = OpenDialogU8Args;
alias SaveDialogNArgs = SaveDialogU8Args;
alias PickFolderNArgs = PickFolderU8Args;

module nfd::raw @feat(LINUX);

struct PathSetEnum {
    void* d1;
    void* d2;
    CUInt d3;
    CInt d4;
    CInt d5;
    CInt d6;
    CInt d7;
    CInt d8;
    CInt d9;
    CInt d10;
    CInt d11;
    CInt p1;
    void* p2;
    void* p3;
}

extern fn Result setWaylandDisplay(void* display) @cname("NFD_SetWaylandDisplay");

module nfd::raw @feat(!LINUX);

struct PathSetEnum {
    void* ptr;
}
