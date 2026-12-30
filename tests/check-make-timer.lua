#!/usr/bin/env lua5.5
-- Tests for the summary table of tools/make-timer.lua.
--   lua tests/check-make-timer.lua        (from anywhere)
local root = (arg[0]:match("^(.*)/[^/]*$") or ".") .. "/.."
local timer = "'" .. (root .. "/tools/make-timer.lua"):gsub("'", "'\\''") .. "'"
local failures = 0

local function check(label, ok, detail)
    if ok then return end
    failures = failures + 1
    print("FAIL " .. label .. (detail and ("\n" .. detail) or ""))
end

-- One session with one stage named by length, as a Makefile runs it.
local function session(length, command)
    local name = ("n"):rep(length)
    local pipe = assert(io.popen(("TIMING=1 lua %s session demo lua %s run %s %s 2>&1")
        :format(timer, timer, name, command)))
    local out = pipe:read("a")
    local _, _, code = pipe:close()
    return code, out, name
end

-- string.format takes no width over 99. The first column is 64 wide until
-- a name needs more.
for _, length in ipairs({ 10, 64, 65, 99, 100, 114, 300 }) do
    local label = "a stage name of " .. length .. " characters"
    local code, out, name = session(length, "true")
    check(label .. " exits 0", code == 0, out)
    local row = out:match("\n(  " .. name .. " +%d+%.%d%ds)\n")
    local total = out:match("\n(  Total script time +%d+%.%d%ds)\n")
    check(label .. " has a row and a total", row and total, out)
    if row and total then
        check(label .. " lines up with the total", #row == #total, out)
        check(label .. " fits its table", #row == math.max(64, length) + 12, out)
    end
end

-- A failed stage keeps its own status, also when the mark makes it long.
local code, out = session(95, "false")
check("a failed stage is marked", out:find("[FAILED (1)]", 1, true), out)
check("a failed stage fails the session", code == 1, out)

if failures > 0 then
    print(failures .. " failed")
    os.exit(1)
end
print("check-make-timer: passed")
