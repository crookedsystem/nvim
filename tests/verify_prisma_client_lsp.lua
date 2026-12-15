local repo = vim.env.NVIM_PRISMA_REPO
local fixture = vim.env.NVIM_PRISMA_FIXTURE
local plugins = vim.fn.stdpath("data") .. "/lazy"
vim.opt.runtimepath:prepend({ repo, plugins .. "/snacks.nvim", plugins .. "/nvim-lspconfig" })
vim.o.swapfile = false
vim.cmd("filetype on")

local function wait_for(predicate, message)
  assert(vim.wait(20000, predicate, 20), message)
end

local function vtsls_clients(buf)
  return vim.lsp.get_clients({ bufnr = buf, name = "vtsls" })
end

local function has_goto_definition(buf)
  return vim.api.nvim_buf_call(buf, function()
    return vim.fn.maparg("gd", "n", false, true).buffer == 1
  end)
end

local function press_goto_definition(text)
  assert(vim.fn.search(text, "cw") > 0, "fixture text is missing: " .. text)
  vim.api.nvim_feedkeys("gd", "x", false)
end

local function open_source(project)
  vim.cmd.edit(fixture .. "/" .. project .. "/src/main.ts")
  local buf = vim.api.nvim_get_current_buf()
  wait_for(function()
    return #vtsls_clients(buf) == 1 and has_goto_definition(buf)
  end, "vtsls did not attach to the TypeScript source")
  return vtsls_clients(buf)[1]
end

-- vtsls는 프로젝트를 다 읽기 전까지 정의 위치로 import 줄을 돌려주므로 생성 파일을 가리킬 때까지 기다린다.
local function wait_for_project_loaded(client, generated)
  assert(vim.fn.search("UserWhereUniqueInput = {}", "cw") > 0, "fixture usage is missing")
  wait_for(function()
    local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
    local response = client:request_sync("textDocument/definition", params, 5000, 0)
    local location = response and response.result and response.result[1]
    return location and vim.uri_to_fname(location.targetUri or location.uri) == generated
  end, "vtsls did not load the fixture project")
end

local function verify_generated_client(project)
  local source_client = open_source(project)
  local generated = fixture .. "/" .. project .. "/node_modules/.prisma/client/index.d.ts"

  wait_for_project_loaded(source_client, generated)
  press_goto_definition("UserWhereUniqueInput = {}")
  wait_for(function()
    return vim.api.nvim_buf_get_name(0) == generated
  end, "gd did not open the generated Prisma types")

  local buf = vim.api.nvim_get_current_buf()
  -- LazyVim은 filetype으로 treesitter를 켜므로 bigfile이 유지되면 강조도 꺼진 채로 남는다.
  assert(vim.bo[buf].filetype == "bigfile", "generated Prisma types must stay a bigfile")
  wait_for(function()
    return #vtsls_clients(buf) == 1 and has_goto_definition(buf)
  end, "vtsls did not attach to the generated Prisma types")
  assert(vtsls_clients(buf)[1].id == source_client.id, "generated types must use the vtsls of their own project")

  press_goto_definition([[BigIntFilter<"User">]])
  wait_for(function()
    return vim.api.nvim_get_current_line():find("export type BigIntFilter", 1, true) == 1
  end, "gd did not move to the type definition inside the generated file")
  assert(#vtsls_clients(buf) == 1, "vtsls must stay attached to the generated Prisma types")
end

local function verify_other_bigfile()
  vim.cmd.edit(fixture .. "/first/node_modules/other-client/index.d.ts")
  local buf = vim.api.nvim_get_current_buf()
  assert(vim.bo[buf].filetype == "bigfile", "other fixture must be a bigfile")
  local attached = vim.wait(1000, function()
    return #vtsls_clients(buf) > 0
  end, 20)
  assert(not attached, "vtsls must not attach to other bigfiles")
end

local function run()
  require("snacks").setup({ bigfile = { enabled = true, notify = false } })
  dofile(repo .. "/lua/config/autocmds.lua")

  local server = dofile(repo .. "/lua/plugins/typescript.lua")[1].opts.servers.vtsls
  vim.lsp.config(
    "vtsls",
    vim.tbl_extend("force", server, { cmd = { vim.fn.stdpath("data") .. "/mason/bin/vtsls", "--stdio" } })
  )
  vim.lsp.enable("vtsls")

  verify_generated_client("first")
  verify_generated_client("second")
  verify_other_bigfile()
end

local ok, err = xpcall(run, debug.traceback)
for _, client in ipairs(vim.lsp.get_clients()) do
  client:stop(true)
end
if not ok then
  io.stderr:write(err .. "\n")
  os.exit(1)
end
print("prisma client lsp verified")
