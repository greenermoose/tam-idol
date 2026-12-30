#!/usr/bin/env lua5.5
-- Check key bindings against the tam-idol keybinding standard. Read-only.
--
--   lua tools/check-keys.lua <repository>       check keys/ and, if the
--                                               program reads keys, require it
--   program --binds | lua tools/check-keys.lua --binds <name>
--
-- Prints one "<name>: <gap>" line per finding; exits 1 if any, 2 on misuse.
--
-- Only key columns of tables, list items that begin with a key, and `bind`
-- lines are read, so prose such as "never bind Alt+Left" is not a finding.
-- A passing check therefore does not prove that the source agrees.

-- Repositories that are the desktop layer, which owns Meta. tam-balm is
-- it on the console (an approved exception; see the standard).
local desktop = { ["tam-pane"] = true, ["tam-stem"] = true,
    ["tam-twig"] = true, ["tamlinux"] = true, ["tam-balm"] = true }

-- The standard Ctrl map: one meaning for each letter.
local ctrl = {
    A = "select-all", C = "copy", D = "close", E = "execute", F = "find",
    G = "guidance", K = "kill-line", L = "clear-screen", N = "new",
    O = "open", P = "pause", Q = "quit", R = "replace", S = "save",
    U = "update", V = "paste", X = "cut", Y = "redo", Z = "undo",
    ["\\"] = "break",
}

local same_as = { H = "Backspace", I = "Tab", J = "Enter", M = "Enter",
    ["["] = "Escape" }

local modifier = { Meta = true, Ctrl = true, Alt = true, Shift = true,
    Super = true, SUPER = true }

local name, gaps, seen = nil, 0, {}

local function gap(text)
    if seen[text] then return end
    seen[text] = true
    gaps = gaps + 1
    print(name .. ": " .. text)
end

-- Judge one chord such as "Ctrl+Alt+Left".
local function chord(c, where)
    local mods, n, rest = {}, 0, c
    while true do
        local m, tail = rest:match("^(%a+)%+(.+)$")
        if not m or not modifier[m] then break end
        mods[m], n, rest = true, n + 1, tail
    end
    if n == 0 then return end
    local key = rest
    local function bad(rule) gap(("%s %s (%s)"):format(c, rule, where)) end
    if mods.Super or mods.SUPER then bad("is spelled Meta") end
    if n > 2 then bad("uses more than two modifiers") end
    if mods.Meta and not desktop[name] then
        bad("binds Meta, which belongs to the desktop")
    end
    if mods.Alt and not mods.Ctrl and not mods.Meta then
        if key == "Left" or key == "Right" or key:match("^F%d+$") then
            bad("is taken by the Linux console")
        end
        if key == "[" or key == "]" then
            bad("begins a terminal control sequence")
        end
    end
    if mods.Ctrl and not mods.Alt and not mods.Meta then
        if #key == 1 and same_as[key:upper()] then
            bad("is the same byte as " .. same_as[key:upper()])
        elseif mods.Shift and key:match("^%a$") then
            bad("cannot be told from Ctrl+" .. key:upper())
        end
    end
end

local function chords(text, where)
    if text:match("%f[%w][CM]%-%a%f[%W]") or text:match("%^%u%f[%W]") then
        gap(("uses C-, M- or ^ notation, not physical key names (%s)")
            :format(where))
    end
    text = text:gsub("%s*%+%s*", "+")
    for word in text:gmatch("[^%s`,;|()]+") do
        -- A range such as "Alt+1–Alt+9" is two chords.
        for part in word:gsub("–", " "):gmatch("%S+") do
            chord(part, where)
        end
    end
end

-- "Ctrl+X" bound to a named action must keep the standard meaning.
local function meaning(key, action, where)
    local letter = key:match("^Ctrl%+(.)$")
    if not letter or not action then return end
    letter = letter:upper()
    local want = ctrl[letter]
    if not want then
        if not same_as[letter] then
            gap(("Ctrl+%s is reserved but runs %s (%s)")
                :format(letter, action, where))
        end
    elseif action ~= want then
        gap(("Ctrl+%s means %s but runs %s (%s)")
            :format(letter, want, action, where))
    end
end

local function cells(line)
    local out = {}
    line = line:gsub("\\|", "\1")
    for cell in line:sub(2):gmatch("([^|]*)|") do
        out[#out + 1] = cell:match("^%s*(.-)%s*$"):gsub("\1", "|")
    end
    return out
end

local function is_key_header(h)
    h = h:lower()
    return h:match("^keys?%f[%A]") or h:match("fallback") or h:match("primary")
        or h:match("^gesture")
end

-- The keys a list item begins with: "- `Ctrl+Q` or `Meta+Backspace` ...".
local function item_keys(line, where)
    local rest = line:match("^%s*[-*] (.*)$")
    if not rest then return end
    local bare = rest:match("^%a+%+%S+")
    if bare then return chords(bare, where) end
    while true do
        local key, tail = rest:match("^`([^`]+)`(.*)$")
        if not key then return end
        chords(key, where)
        rest = tail:match("^ or (.*)$") or tail:match("^ and (.*)$")
            or tail:match("^, (.*)$") or tail:match("^ ?/ ?(.*)$")
        if not rest then return end
    end
end

local function document(text)
    local columns, header, widget = nil, nil, nil
    local number = 0
    for line in (text .. "\n"):gmatch("([^\n]*)\n") do
        number = number + 1
        local where = "keys/keybindings.md:" .. number
        if line:sub(1, 1) == "|" then
            local row = cells(line)
            if not header then
                header, columns = row, {}
                for i, h in ipairs(row) do
                    if is_key_header(h) then columns[#columns + 1] = i end
                    if h:match("Widget") or h == "Action" then widget = i end
                end
            elseif not line:match("^|[%s:|-]+$") then
                for _, i in ipairs(columns) do chords(row[i] or "", where) end
                local key = row[1] and row[1]:match("^`([^`]+)`$")
                local action = widget and row[widget]
                    and row[widget]:match("^`([%l%d-]+)`")
                if key and action and columns[1] == 1 then
                    meaning(key, action, where)
                end
            end
        else
            header, columns, widget = nil, nil, nil
            item_keys(line, where)
            local bound, action = line:match("^bind%s+(.-)%s+([%l%d-]+)%s*$")
            if bound then
                chords(bound:gsub('"', ""), where)
                meaning(bound, action, where)
            end
        end
    end
end

-- The "context, key, action, title" lines that --binds prints.
local function binds(text)
    for line in text:gmatch("[^\n]+") do
        local context, key, action = line:match("^([^\t]*)\t([^\t]*)\t([^\t]*)")
        if context then
            local where = "--binds, " .. context
            chords(key, where)
            meaning(key, action, where)
        end
    end
end

local function read(path)
    local f = io.open(path, "rb")
    if not f then return nil end
    local text = f:read("a")
    f:close()
    return text
end

local function quote(s) return "'" .. s:gsub("'", "'\\''") .. "'" end

-- Does a tracked file under src/ read key presses?
local function reads_keys(repo)
    local cmd = "git -C " .. quote(repo) .. " grep -lE " ..
        quote("TAM_KEY_|tam_key_|tam_tty_raw|cfmakeraw|atom_win_key|" ..
              "wl_keyboard_listener|tam_keymap_key|tcsetattr") ..
        " -- src ':(exclude)src/**/vendor/**' 2>/dev/null"
    local pipe = io.popen(cmd)
    local first = pipe:read("l")
    pipe:close()
    return first
end

local function repository(repo)
    local pipe = io.popen("cd " .. quote(repo) .. " && pwd")
    local full = pipe:read("l")
    pipe:close()
    if not full then
        io.stderr:write("check-keys: no such directory: " .. repo .. "\n")
        os.exit(2)
    end
    name = full:match("([^/]+)$")
    -- tam-idol holds the standard; libtam decodes keys for others.
    if name == "tam-idol" then return end
    local text = read(repo .. "/keys/keybindings.md")
    if not text then
        local file = name ~= "libtam" and reads_keys(repo)
        if file then
            gap("reads keys (" .. file .. ") but has no keys/keybindings.md")
        end
        return
    end
    if not read(repo .. "/keys/README-keys") then gap("missing keys/README-keys") end
    if not text:find("tam-idol/blob/dev/keys/keybindings.md", 1, true)
        and not text:find("tam-idol/keys/keybindings.md", 1, true) then
        gap("keys/keybindings.md does not link to the tam-idol standard")
    end
    document(text)
end

if arg[1] == "--binds" and arg[2] and not arg[3] then
    name = arg[2]
    binds(io.read("a"))
elseif arg[1] and arg[1]:sub(1, 1) ~= "-" and not arg[2] then
    repository(arg[1])
else
    io.stderr:write("usage: check-keys.lua <repository> | --binds <name>\n")
    os.exit(2)
end
os.exit(gaps == 0 and 0 or 1)
