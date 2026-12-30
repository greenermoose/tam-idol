#!/usr/bin/env lua5.5
-- Refuse plain `lua` shebangs, `/usr/bin/lua`, and `LUA ?= lua` in Makefiles.
-- All four supported rootstocks ship `/usr/bin/lua5.5`, while Alpine lacks
-- plain `lua` and Gentoo's plain `lua` is 5.4 (Plan 85).
--
--   lua5.5 tools/check-lua55.lua <repository>
--
-- Prints one "<name>: <file>:<line>: <finding>" line per issue; exits 1 if
-- any, 0 if clean, 2 on misuse. Add "lua55-allow" on a line for an intentional
-- legacy-compatibility pattern.

local repo = arg[1]
if not repo or repo == "-h" or repo == "--help" or arg[2] then
    io.stderr:write("usage: check-lua55.lua <repository>\n")
    os.exit(2)
end
repo = repo:gsub("/+$", "")
local name = repo:match("([^/]+)$") or repo

local skip_dir = {
    work = true, bugs = true, plans = true, ideas = true, reviews = true,
    docs = true, arch = true, knowledge = true, notes = true, reports = true,
    build = true, [".git"] = true, fault = true, faults = true, upstream = true,
    blame = true, ecosystem = true, fleet = true, audit = true, status = true,
    timing = true, research = true, procedures = true, recovery = true,
    virtues = true, coordination = true, ["benign-messages"] = true,
    config = true, system = true,
}

local skip_file = {
    ["ROADMAP.md"] = true, ["AI-BLAME.md"] = true, ["CHANGELOG.md"] = true,
    ["HISTORY.md"] = true, ["PRIORITIES.md"] = true, ["DECISIONS.md"] = true,
    ["CHECKLISTS.md"] = true, ["GLOSSARY.md"] = true, ["LIFECYCLE.md"] = true,
    ["CULTIVARS.md"] = true, ["FAULTS.md"] = true, ["UPSTREAM.md"] = true,
    ["AGENTS.md"] = true, ["CLAUDE.md"] = true, ["README"] = true,
    ["README.md"] = true,
}

-- Legacy-cultivar compatibility files that intentionally match or test old
-- `#!/usr/bin/env lua` / `/usr/bin/lua` inputs.
local legacy_compat = {
    ["grow/lua/tam_grow/layout.lua"] = true,
    ["grow/lua/tam_grow/session.lua"] = true,
    ["tests/grow/test_layout.lua"] = true,
    ["tests/grow/test_session_settings.lua"] = true,
    ["tests/grow/test_preflight.lua"] = true,
    ["src/commands/tam-shell/tests/test_control_helpers.lua"] = true,
    ["tools/check-lua55.lua"] = true,
    ["tests/check-lua55.lua"] = true,
    ["src/demo.mk"] = true,
    ["tests/lua/main.lua"] = true,
    ["packaging/arch/chromium-tamlinux.hook"] = true,
}

local function should_skip(rel)
    if skip_file[rel] or legacy_compat[rel] then return true end
    local first = rel:match("^([^/]+)/")
    if first and skip_dir[first] then return true end
    if rel:match("%.md$") then return true end
    return false
end

local function list_files(root)
    local files = {}
    local p = io.popen(string.format("git -C %q ls-files 2>/dev/null", root))
    if p then
        for line in p:lines() do files[#files + 1] = line end
        p:close()
    end
    if #files > 0 then return files end
    local fp = io.popen(string.format("cd %q && find . -type f 2>/dev/null", root))
    if fp then
        for line in fp:lines() do
            files[#files + 1] = line:gsub("^%./", "")
        end
        fp:close()
    end
    return files
end

local findings = 0
local function report(rel, lineno, msg)
    findings = findings + 1
    print(("%s: %s:%d: %s"):format(name, rel, lineno, msg))
end

for _, rel in ipairs(list_files(repo)) do
    if not should_skip(rel) then
        local f = io.open(repo .. "/" .. rel, "rb")
        if f then
            local data = f:read("a")
            f:close()
            if data and not data:sub(1, 4096):find("\0", 1, true) then
                local is_makefile = (rel == "Makefile" or rel:match("/Makefile$") ~= nil)
                local lineno = 0
                for line in (data .. "\n"):gmatch("(.-)\n") do
                    lineno = lineno + 1
                    if not line:find("lua55-allow", 1, true) then
                        if lineno == 1 then
                            if line:match("^#!/usr/bin/env lua%f[^%w_.-]") then
                                report(rel, 1, "plain lua shebang (use #!/usr/bin/env lua5.5)")
                            elseif line:match("^#!/usr/bin/lua%f[^%w_.-]") then
                                report(rel, 1, "plain /usr/bin/lua shebang (use /usr/bin/lua5.5)")
                            end
                        else
                            if line:match("/usr/bin/lua%f[^%w_.-]") then
                                report(rel, lineno, "plain /usr/bin/lua reference (use /usr/bin/lua5.5)")
                            end
                        end
                        if is_makefile and line:match("^%s*LUA%s*%?=%s*lua%s*$") then
                            report(rel, lineno, "Makefile defaults LUA ?= lua (use LUA ?= lua5.5)")
                        end
                    end
                end
            end
        end
    end
end

os.exit(findings == 0 and 0 or 1)
