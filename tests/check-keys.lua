#!/usr/bin/env lua5.5
-- Tests for tools/check-keys.lua and its use by tools/idol-check.
--   lua tests/check-keys.lua        (from anywhere)
local root = (arg[0]:match("^(.*)/[^/]*$") or ".") .. "/.."
local failures = 0

local function quote(s) return "'" .. s:gsub("'", "'\\''") .. "'" end

local function run(cmd)
    local pipe = io.popen(cmd .. " 2>&1")
    local out = pipe:read("a")
    local _, _, code = pipe:close()
    return code, out
end

local function check(label, ok, detail)
    if ok then return end
    failures = failures + 1
    print("FAIL " .. label .. (detail and ("\n" .. detail) or ""))
end

local tmp = select(2, run("mktemp -d")):match("^(%S+)")
assert(tmp and tmp:sub(1, 1) == "/", "mktemp failed")

local function write(path, text)
    assert(os.execute("mkdir -p " .. quote(path:match("^(.*)/"))))
    local f = assert(io.open(path, "wb"))
    f:write(text)
    f:close()
end

local link = "[standard](https://github.com/greenermoose/tam-idol/blob/dev/keys/keybindings.md)\n"
local tool = "lua " .. quote(root .. "/tools/check-keys.lua") .. " "

-- Passing sample: allowed keys, and banned ones only in prose.
write(tmp .. "/good/keys/README-keys", "KEYS\n")
write(tmp .. "/good/keys/keybindings.md", link .. [[
Never bind `Alt+Left` or `Meta+Q`.

| Key | Widget | Behavior |
| --- | --- | --- |
| `Ctrl+C` | `copy` | Copy |
| `Ctrl+B` | *(reserved)* | No-op |
| `Ctrl+Shift+Left` | `select-word-left` | Select |
| `Alt+1`–`Alt+9` | `tab` | Tabs |

| `other` binding | Old |
| --- | --- |
| `Ctrl+J` | Next |

- `Ctrl+Q` or `Escape` quits; `Ctrl+C` is not `Meta+C`.
]])
local code, out = run(tool .. quote(tmp .. "/good"))
check("passing sample", code == 0 and out == "", out)

-- Failing sample: every rule once.
write(tmp .. "/bad/keys/keybindings.md", [[
| Key | Widget |
| --- | --- |
| `Meta+Backspace` | `quit` |
| `Ctrl+S` | `sort` |
| `Ctrl+T` | `tabs` |
| `Alt+Left` | `back` |
| `Alt+[` | `tab-prev` |
| Ctrl+H | `help` |
| `Ctrl+Shift+S` | `shot` |
| `Ctrl+Alt+Shift+Q` | `x` |
| `^X` | `cut` |

bind Ctrl+U clear

- `Ctrl+Q` or `Meta + Delete` closes.
]])
code, out = run(tool .. quote(tmp .. "/bad"))
check("failing sample exit", code == 1, out)
for _, want in ipairs({
    "missing keys/README-keys",
    "does not link to the tam-idol standard",
    "Meta+Backspace binds Meta",
    "Ctrl+S means save but runs sort",
    "Ctrl+T is reserved but runs tabs",
    "Alt+Left is taken by the Linux console",
    "Alt+[ begins a terminal control sequence",
    "Ctrl+H is the same byte as Backspace",
    "Ctrl+Shift+S cannot be told from Ctrl+S",
    "Ctrl+Alt+Shift+Q uses more than two modifiers",
    "uses C-, M- or ^ notation",
    "Ctrl+U means update but runs clear",
    "Meta+Delete binds Meta",
}) do
    check("reports " .. want, out:find(want, 1, true), out)
end

-- A program that reads keys needs a key file.
write(tmp .. "/silent/src/main.c", "void f(void) { tam_tty_raw(t, true); }\n")
assert(os.execute("git init -q " .. quote(tmp .. "/silent") ..
    " && git -C " .. quote(tmp .. "/silent") .. " add src"))
code, out = run(tool .. quote(tmp .. "/silent"))
check("missing key file", code == 1 and out:find("has no keys/keybindings.md", 1, true), out)

-- --binds output.
code, out = run("printf 'list\\tCtrl+O\\topen\\tOpen\\n' | " .. tool .. "--binds demo")
check("passing binds", code == 0 and out == "", out)
code, out = run("printf 'list\\tCtrl+S\\tsort\\tSort\\n' | " .. tool .. "--binds demo")
check("failing binds", code == 1 and out:find("Ctrl+S means save", 1, true), out)

-- idol-check reports the same findings.
code, out = run(quote(root .. "/tools/idol-check") .. " " .. quote(tmp .. "/bad"))
check("idol-check includes keys", code == 1 and out:find("bad: Alt+Left", 1, true), out)

assert(os.execute("rm -rf " .. quote(tmp)))
if failures > 0 then
    print(failures .. " failed")
    os.exit(1)
end
print("check-keys: all tests passed")
