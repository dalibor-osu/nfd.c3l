module nfd;

import nfd::raw;

excuse {
    CANCELLED,
    FAILED
}

alias WindowHandle = raw::WindowHandle;

struct Filter {
    String name;
    String spec;
}

fn void? init() => check(raw::init());

fn void quit() => raw::quit();

fn String getError() => raw::getError().str_view();

fn void clearError() => raw::clearError();

fn String? openFile(
    Allocator allocator,
    Filter[] filters = {},
    String defaultPath = "",
    WindowHandle parent = {},
    String title = "",
    String acceptLabel = "",
    String cancelLabel = ""
) {
    @pool() {
        raw::OpenDialogU8Args args = openArgs(filters, defaultPath, parent, title, acceptLabel, cancelLabel);
        char* path;
        check(raw::openDialogU8With(&path, &args))!;
        return takePath(allocator, path);
    };
}

fn String[]? openFiles(
    Allocator allocator,
    Filter[] filters = {},
    String defaultPath = "",
    WindowHandle parent = {},
    String title = "",
    String acceptLabel = "",
    String cancelLabel = ""
) {
    @pool() {
        raw::OpenDialogU8Args args = openArgs(filters, defaultPath, parent, title, acceptLabel, cancelLabel);
        raw::PathSet pathSet;
        check(raw::openDialogMultipleU8With(&pathSet, &args))!;
        return takePathSet(allocator, pathSet);
    };
}

fn String? saveFile(
    Allocator allocator,
    Filter[] filters = {},
    String defaultPath = "",
    String defaultName = "",
    WindowHandle parent = {},
    String title = "",
    String acceptLabel = "",
    String cancelLabel = ""
) {
    @pool() {
        raw::SaveDialogU8Args args = {
            .filterList = rawFilters(filters),
            .filterCount = (CUInt)filters.len,
            .defaultPath = optionalZstr(defaultPath),
            .defaultName = optionalZstr(defaultName),
            .parentWindow = parent,
            .title = optionalZstr(title),
            .acceptLabel = optionalZstr(acceptLabel),
            .cancelLabel = optionalZstr(cancelLabel)
        };
        char* path;
        check(raw::saveDialogU8With(&path, &args))!;
        return takePath(allocator, path);
    };
}

fn String? pickFolder(
    Allocator allocator,
    String defaultPath = "",
    WindowHandle parent = {},
    String title = "",
    String acceptLabel = "",
    String cancelLabel = ""
) {
    @pool() {
        raw::PickFolderU8Args args = folderArgs(defaultPath, parent, title, acceptLabel, cancelLabel);
        char* path;
        check(raw::pickFolderU8With(&path, &args))!;
        return takePath(allocator, path);
    };
}

fn String[]? pickFolders(
    Allocator allocator,
    String defaultPath = "",
    WindowHandle parent = {},
    String title = "",
    String acceptLabel = "",
    String cancelLabel = ""
) {
    @pool() {
        raw::PickFolderU8Args args = folderArgs(defaultPath, parent, title, acceptLabel, cancelLabel);
        raw::PathSet pathSet;
        check(raw::pickFolderMultipleU8With(&pathSet, &args))!;
        return takePathSet(allocator, pathSet);
    };
}

fn void freePaths(Allocator allocator, String[] paths) {
    foreach (path : paths) path.free(allocator);
    alloc::free(allocator, paths);
}

fn void? check(raw::Result result) @private {
    switch (result) {
        case OKAY: return;
        case CANCEL: return CANCELLED~;
        case ERROR: return FAILED~;
    }
}

fn ZString optionalZstr(String text) @private => text.len ? text.zstr_tcopy() : null;

fn raw::FilterItemU8* rawFilters(Filter[] filters) @private {
    if (!filters.len) return null;
    raw::FilterItemU8[] items = mem::talloc_array(raw::FilterItemU8, filters.len);
    foreach (i, filter : filters) {
        items[i] = { .name = filter.name.zstr_tcopy(), .spec = filter.spec.zstr_tcopy() };
    }
    return items.ptr;
}

fn raw::OpenDialogU8Args openArgs(
    Filter[] filters,
    String defaultPath,
    WindowHandle parent,
    String title,
    String acceptLabel,
    String cancelLabel
) @private => {
    .filterList = rawFilters(filters),
    .filterCount = (CUInt)filters.len,
    .defaultPath = optionalZstr(defaultPath),
    .parentWindow = parent,
    .title = optionalZstr(title),
    .acceptLabel = optionalZstr(acceptLabel),
    .cancelLabel = optionalZstr(cancelLabel)
};

fn raw::PickFolderU8Args folderArgs(
    String defaultPath,
    WindowHandle parent,
    String title,
    String acceptLabel,
    String cancelLabel
) @private => {
    .defaultPath = optionalZstr(defaultPath),
    .parentWindow = parent,
    .title = optionalZstr(title),
    .acceptLabel = optionalZstr(acceptLabel),
    .cancelLabel = optionalZstr(cancelLabel)
};

fn String takePath(Allocator allocator, char* path) @private {
    defer raw::freePathU8(path);
    return ((ZString)path).copy(allocator);
}

fn String[]? takePathSet(Allocator allocator, raw::PathSet pathSet) @private {
    defer raw::pathSetFree(pathSet);

    raw::PathSetSize count;
    check(raw::pathSetGetCount(pathSet, &count))!;

    raw::PathSetEnum enumerator;
    check(raw::pathSetGetEnum(pathSet, &enumerator))!;
    defer raw::pathSetFreeEnum(&enumerator);

    String[] paths = alloc::alloc_array(allocator, String, (sz)count);
    sz used = 0;
    defer catch freePaths(allocator, paths[:used]);

    while (used < paths.len) {
        char* path;
        check(raw::pathSetEnumNextU8(&enumerator, &path))!;
        if (!path) break;
        defer raw::pathSetFreePathU8(path);
        paths[used++] = ((ZString)path).copy(allocator);
    }
    return paths[:used];
}
