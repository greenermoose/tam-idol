#!/usr/bin/env lua5.5
-- Unit tests for tools/check-lua55.lua.

local here = arg[0]:match("^(.*)/[^/]+$") or "."
local checker = here .. "/../tools/check-lua55.lua"

local function run_check(dir)
    local p = assert(io.popen(string.format("lua5.5 %q %q 2>&1", checker, dir)))
    local out = p:read("a")
    local ok = p:close()
    return ok == true or ok == 0, out
end

local function write(path, text)
    local dir = path:match("^(.*)/[^/]+$")
    if dir then os.execute(string.format("mkdir -p %q", dir)) end
    local f = assert(io.open(path, "wb"))
    f:write(text)
    f:close()
end

local tmp = assert(io.popen("mktemp -d")):read("l")
local function cleanup() os.execute(string.format("rm -rf %q", tmp)) end

local ok_all, err = xpcall(function()
    -- 1. Clean repo passes.
    local clean = tmp .. "/clean"
    write(clean .. "/Makefile", "LUA ?= lua5.5\n")
    write(clean .. "/tools/ok.lua", "#!/usr/bin/env lua5.5\nprint('/usr/bin/lua5.5')\n")
    write(clean .. "/work/W1-old", "#!/usr/bin/env lua\n/usr/bin/lua\n")
    local ok, out = run_check(clean)
    assert(ok, "expected clean repo to pass, got:\n" .. out)

    -- 2. Bad shebangs, /usr/bin/lua, and LUA ?= lua are refused.
    local bad = tmp .. "/bad"
    write(bad .. "/Makefile", "LUA ?= lua\n")
    write(bad .. "/bin/a", "#!/usr/bin/env lua\n")
    write(bad .. "/bin/b", "#!/usr/bin/lua -E\n")
    write(bad .. "/bin/c", "#!/bin/sh\nexec /usr/bin/lua -E foo.lua\n")
    write(bad .. "/bin/allowed", "#!/bin/sh\n# /usr/bin/lua lua55-allow\n")
    ok, out = run_check(bad)
    assert(not ok, "expected bad repo to fail")
    assert(out:find("Makefile:1:", 1, true), out)
    assert(out:find("bin/a:1:", 1, true), out)
    assert(out:find("bin/b:1:", 1, true), out)
    assert(out:find("bin/c:2:", 1, true), out)
    assert(not out:find("bin/allowed", 1, true), out)
end, debug.traceback)

cleanup()
if not ok_all then
    io.stderr:write(err .. "\n")
    os.exit(1)
end
print("check-lua55: ok")
