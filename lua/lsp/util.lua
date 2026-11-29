-- Helpers for deciding, per buffer, which language server should attach.
local M = {}

--- Read and decode a JSON file located under {root}.
---@param root string
---@param ... string Path segments relative to {root}
---@return table?
function M.read_json(root, ...)
  local path = vim.fs.joinpath(root, ...)
  local ok, lines = pcall(vim.fn.readfile, path)

  if not ok or type(lines) ~= "table" or #lines == 0 then
    return nil
  end

  local decoded_ok, decoded = pcall(vim.json.decode, table.concat(lines, "\n"))

  return decoded_ok and decoded or nil
end

--- True when the project at {root} is a Vue/Nuxt project.
---@param root string
---@return boolean
function M.is_vue_project(root)
  local pkg = M.read_json(root, "package.json")

  if pkg then
    local deps = vim.tbl_extend("force", pkg.dependencies or {}, pkg.devDependencies or {})

    if deps.vue or deps.nuxt or deps["@vue/compiler-sfc"] then
      return true
    end
  end

  return vim.fn.glob(vim.fs.joinpath(root, "vue.config.*")) ~= ""
end

--- Major version of the TypeScript compiler installed in the project, if any.
---@param root string
---@return integer?
function M.ts_major(root)
  local pkg = M.read_json(root, "node_modules", "typescript", "package.json")

  if not pkg or type(pkg.version) ~= "string" then
    return nil
  end

  return tonumber(pkg.version:match("^(%d+)"))
end

return M
