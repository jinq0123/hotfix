package.path = "../lua/?.lua;" .. package.path

local hotfix = require("hotfix.hotfix")

print("Test custom searchers ...")

local CODE_FILE = "codes.txt"
local CUSTOM_MODULE_NAME = "code_txt_module_name"
local function write_code_file(context)
    local f = assert(io.open(CODE_FILE, "w+"))
    f:write(context)
    assert(f:close())
end

local function custom_searcher(module_name)
    if module_name == CUSTOM_MODULE_NAME then
        local f = assert(io.open(CODE_FILE, "r"))
        local content = f:read("a")
        assert(f:close())
        return load(content, module_name)
    end
end

table.insert(package.searchers, custom_searcher)
print("add custom searcher")

write_code_file([[
    local M = {}
    function M.foo()
        return "old"
    end
    return M
]])

package.loaded[CUSTOM_MODULE_NAME] = nil
local test_module = require(CUSTOM_MODULE_NAME)
assert(test_module.foo() == "old", "Initial module should return 'old'")

write_code_file([[
    local M = {}
    function M.foo()
        return "new"
    end
    return M
]])

hotfix.hotfix_module(CUSTOM_MODULE_NAME)
assert(test_module.foo() == "new", "Hotfixed module should return 'new'")

for i = #package.searchers, 1, -1 do
    if package.searchers[i] == custom_searcher then
        table.remove(package.searchers, i)
        print("remove custom searcher")
        break
    end
end

print("Test OK!")
