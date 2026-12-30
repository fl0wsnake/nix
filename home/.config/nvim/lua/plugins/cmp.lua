return {
  'https://github.com/hrsh7th/nvim-cmp',
  dependencies = {
    'https://github.com/hrsh7th/cmp-nvim-lsp',
    'https://github.com/hrsh7th/cmp-buffer',
    'https://github.com/hrsh7th/cmp-path',
    {
      'https://github.com/saadparwaiz1/cmp_luasnip',
      dependencies = {
        "https://github.com/L3MON4D3/LuaSnip",
        build = "make install_jsregexp",
        dependencies = { "rafamadriz/friendly-snippets" },
        init = function()
          local ls = require 'luasnip'
          vim.keymap.set({ 'i', 's' }, '<c-j>', function() if ls.locally_jumpable(1) then ls.jump(1) end end)
          vim.keymap.set({ 'i', 's' }, '<c-k>', function() if ls.locally_jumpable(-1) then ls.jump(-1) end end)
          ls.add_snippets("zig", {
            ls.snippet("print", {
              ls.text_node({ "std.debug.print(\"\\n\", .{});" }),
            }),
            ls.snippet("gpa", {
              ls.text_node({ "gpa: std.mem.Allocator" }),
            }),
            ls.snippet("NULL", {
              ls.text_node({ "const NULL = @as(?*anyopaque, null);" }),
            }),

          })
          ls.add_snippets("go", {
            ls.snippet("iferr", {
              ls.text_node({ "if err != nil {", "\tlog.Fatal(err)", "}" }),
            }),
          })
          ls.add_snippets("go", {
            ls.snippet("pln", {
              ls.text_node({ "fmt.Println()" }),
            }),
          })
        end
      },
    }
  },
  init = function()
    local cmp = require 'cmp'
    require("luasnip.loaders.from_vscode").lazy_load()
    cmp.setup {
      expand = function() end,
      preselect = cmp.PreselectMode.None, -- INFO: preselect dumb completions, bye
      completion = {
        autocomplete = { cmp.TriggerEvent.InsertEnter, cmp.TriggerEvent.TextChanged },
      },
      performance = {   -- fix sources.buffer lag on large files. NOTE: if doesn't help can add sources.{name = 'buffer', option.getbufnrs = ...}
        debounce = 150, -- Increase to reduce update frequency
        throttle = 30,  -- Minimum time between updates
        fetching_timeout = 200,
      },
      sources = {
        { name = 'nvim_lsp', },
        { name = 'luasnip', },
        { name = 'path', },
        { name = 'buffer' },
      },
      mapping = cmp.mapping.preset.insert({
        ['<C-space>'] = cmp.mapping.confirm {
          behavior = cmp.ConfirmBehavior.Insert, select = true,
        },
        ['<C-y>'] = cmp.mapping.scroll_docs(-4),
        ['<C-e>'] = cmp.mapping.scroll_docs(4),
        ['<C-p>'] = cmp.mapping.scroll_docs(-4),
        ['<C-n>'] = cmp.mapping.scroll_docs(4),
        ['<C-k>'] = cmp.mapping.select_prev_item(),
        ['<C-j>'] = cmp.mapping.select_next_item(),
        ['<C-u>'] = function()
          cmp.select_prev_item({ count = 8 })
        end,
        ['<C-d>'] = function()
          cmp.select_next_item({ count = 8 })
        end,
        ['<Tab>'] = cmp.mapping(function(fallback)
          if cmp.visible() then
            cmp.select_next_item()
          else
            fallback()
          end
        end, { 'i', 's' }),
        ['<S-Tab>'] = cmp.mapping(function(fallback)
          if cmp.visible() then
            cmp.select_prev_item()
          else
            fallback()
          end
        end, { 'i', 's' }),
      }),
    }
    local cmp_buffer_index_cleanup = vim.api.nvim_create_augroup('cmp_buffer_index_cleanup', { clear = true })
    vim.api.nvim_create_autocmd('BufHidden', {
      group = cmp_buffer_index_cleanup,
      callback = function(args)
        -- Fix cmp-buffer hoarding word indexes from hidden buffers, rebuild on bufload instead. May fix cumulative lag.
        for _, cmp_source in pairs(cmp.get_registered_sources()) do
          if cmp_source.name == 'buffer' then
            local indexed_buffer = cmp_source.source.buffers[args.buf]
            if indexed_buffer then
              indexed_buffer:close()
            end
            return
          end
        end
      end,
    })
  end
}
