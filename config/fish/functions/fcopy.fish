function fcopy --wraps=fd --description 'fd の結果を Finder 互換クリップボードへ'
    if test (count $argv) -eq 0
        echo "Usage: fcopy [fd-options]" >&2
        return 1
    end

    # 1) fd で絶対パスを NUL 区切り取得
    set -l files (fd -a -0 $argv | string split0)   # -a = --absolute-path
    if test (count $files) -eq 0
        echo "fcopy: no match" >&2
        return 1
    end

    # 2) JavaScript for Automation で NSPasteboard に file-url を書き込む
    echo 'ObjC.import("AppKit");
const args = $.NSProcessInfo.processInfo.arguments;
const argv = ObjC.deepUnwrap(args);

const pb = $.NSPasteboard.generalPasteboard;
pb.clearContents;

const urls = $.NSMutableArray.alloc.init;
// Skip the first few arguments which are osascript-related
for (let i = 3; i < argv.length; i++) {
    const path = argv[i];
    const url = $.NSURL.fileURLWithPath(path);
    urls.addObject(url);
}
pb.writeObjects(urls);' | osascript -l JavaScript - $files
end