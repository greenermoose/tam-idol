# Tamlinux Lua module standard

Apply this standard when writing or rewriting Lua modules and standalone
Lua scripts for tests, builds, and tools in any Tamlinux repository.
Target Lua 5.5 for standalone scripts. Write one source file that runs
unchanged under stock `lua` and `tam-moon`, and select the runner in the
caller after comparing behavior and speed. Avoid new LuaJIT dependencies.

For embedded Lua, follow the host's runtime and loader. For example,
`tam-pane` embeds Lua 5.5 and exposes a restricted set of libraries.

## Modules and imports

- Define `local M = {}`, add public functions with `function M.name(...)`,
  and finish with `return M`. Keep private functions and data local. Avoid
  `module()`, `package.seeall`, global exports, and manual writes to
  `package.loaded`.
- Keep imports free of operational side effects. Handle `arg`, reporting,
  and exit status in the entry point. Put file writes, process launches,
  and other operations behind explicit calls. Pass configuration and
  state as arguments or create an instance for each caller that needs
  isolated state.
- Give new modules a canonical dotted name under the owning component,
  such as `tam_twig.tags`. Preserve names existing callers use. Bind the
  module with `local tags = require("tam_twig.tags")` and call functions
  through that table. Keep dependencies acyclic. The first file-backed
  `require` searches for, loads, and runs the module. Later imports by the
  same name return the cached table, which callers share in that Lua state.
- Import dependencies at file scope or during one-time initialization.
  Keep `require` out of loops and per-event handlers. Localize a function
  in a hot path only if profiling shows a benefit and capturing it once
  preserves the intended behavior.

## Entry points and module paths

- Set `package.path` in the runner or launcher before importing project
  code. Resolve checkout paths from the runner's location or pass an
  explicit absolute root from Make. Preserve existing Make targets and use
  `LUA ?= lua` in Makefiles that invoke Lua 5.5. Reuse libtam's
  `tam_test` for test suites that fit its runner.
- For installed modules, derive the module root from the configured
  install layout. For example, use `$(PREFIX)/share/tamlinux/lua/?.lua`
  to resolve `tam_twig.tags` to `tam_twig/tags.lua` under that root.
  Use `DESTDIR` for staging files during installation and the configured
  runtime prefix in the launcher.
- For privileged entry points, run the selected interpreter with `-E` to
  ignore ambient Lua startup settings. Set `package.path` and
  `package.cpath` explicitly to trusted absolute templates before the
  first import. Set `package.cpath` to an empty string when the program
  needs no loadable native modules.

## Example

Save the module as `lua/tam_twig/tags.lua` in the checkout.

```lua
local M = {}

function M.label(n)
    return ("Tag %d"):format(n)
end

return M
```

Save the entry point as `tools/show-tag.lua`. It takes the absolute module
root as its first argument. A Make recipe can run
`$(LUA) tools/show-tag.lua "$(abspath lua)"`.

```lua
local module_root = assert(arg[1], "expected an absolute module root")
assert(module_root:sub(1, 1) == "/", "module root must be absolute")
package.path = module_root .. "/?.lua"

local tags = require("tam_twig.tags")
print(tags.label(2))
```

Check modules under both stock `lua` and `tam-moon` through the normal
Make target or runner. When changing how a launcher finds modules, also
run it from another directory with the intended module root.

[Lua 5.5 reference manual](https://www.lua.org/manual/5.5/)
