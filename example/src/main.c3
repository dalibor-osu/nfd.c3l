module example;

import nfd;
import std::io;

const nfd::Filter[*] FILTERS = {
    { "Images", "png,jpg,jpeg" },
    { "Text files", "txt,md" }
};

fn void printPath(String path) {
    io::printfn("  %s", path);
    path.free(mem);
}

fn void printPaths(String[] paths) {
    foreach (path : paths) io::printfn("  %s", path);
    nfd::freePaths(mem, paths);
}

fn void? runDialog(String dialog) {
    nfd::Filter[] filters = &FILTERS;
    switch (dialog) {
        case "open":
            printPath(nfd::openFile(mem, filters: filters, title: "Open one file")!);
        case "open-many":
            printPaths(nfd::openFiles(mem, filters: filters, title: "Open several files")!);
        case "save":
            printPath(nfd::saveFile(mem, filters: filters, defaultName: "untitled.txt", title: "Save a file")!);
        case "folder":
            printPath(nfd::pickFolder(mem, title: "Pick one folder")!);
        case "folder-many":
            printPaths(nfd::pickFolders(mem, title: "Pick several folders")!);
        default:
            io::printn("  unknown dialog");
    }
}

fn int main(String[] args) {
    if (catch nfd::init()) {
        io::printfn("Failed to initialize: %s", nfd::getError());
        return 1;
    }
    defer nfd::quit();

    String[] dialogs = args[1..];
    if (!dialogs.len) dialogs = { "open", "open-many", "save", "folder", "folder-many" };

    foreach (dialog : dialogs) {
        io::printfn("%s:", dialog);
        if (catch reason = runDialog(dialog)) {
            if (reason == nfd::CANCELLED) {
                io::printn("  cancelled");
                continue;
            }
            io::printfn("  failed: %s", nfd::getError());
            nfd::clearError();
        }
    }
    return 0;
}
