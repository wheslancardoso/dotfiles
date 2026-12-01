return {
  -- 🍞 Dropbar: Breadcrumbs clicáveis e navegáveis estilo VS Code no topo do buffer
  {
    "Bekaboo/dropbar.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      bar = {
        enable = function(buf, win)
          return vim.api.nvim_buf_is_valid(buf)
            and vim.api.nvim_win_is_valid(win)
            and vim.wo[win].winbar == ""
            and vim.bo[buf].buftype == ""
            and vim.bo[buf].filetype ~= ""
        end,
      },
    },
  },

  -- ⌨️ Which-Key com agrupamento de categorias sem atrito
  {
    "folke/which-key.nvim",
    opts = {
      spec = {
        { "<leader>D", group = "Database (Dadbod)", icon = " " },
        { "<leader>R", group = "REST API (Kulala)", icon = "󰖟 " },
        { "<leader>r", group = "Refactor", icon = "󰑕 " },
        { "<leader>F", group = "Flutter Mobile", icon = " " },
        { "<leader>a", group = "AI Agent (Antigravity)", icon = "󰚩 " },
        { "<leader>u", group = "UI / Visual Toggles", icon = "󰔡 " },
        { "<leader>gm", group = "Git Conflicts / Merge", icon = " " },
        { "<leader>j", group = "Java (JDTLS)", icon = " " },
        { "<leader>jg", group = "Generate (Getters/Construtor)", icon = "󰏫 " },
        { "<leader>jm", group = "Maven / Spring Boot", icon = "󰔚 " },
        { "<leader>jr", group = "Refactor / Extração", icon = "󰑕 " },
        { "<leader>jt", group = "Test (JUnit)", icon = "󰙨 " },
      },
    },
  },

  -- 🧘 Zen Mode: Ambiente hiperfocado sem distrações
  {
    "folke/zen-mode.nvim",
    cmd = "ZenMode",
    keys = {
      { "<leader>z", "<cmd>ZenMode<cr>", desc = "Zen Mode (Hiperfoco)" },
      { "<leader>uz", "<cmd>ZenMode<cr>", desc = "Toggle Zen Mode" },
    },
    opts = {
      window = {
        backdrop = 0.95,
        width = 120,
        height = 1,
        options = {
          signcolumn = "no",
          number = false,
          relativenumber = false,
          cursorline = true,
          cursorcolumn = false,
          foldcolumn = "0",
          list = false,
        },
      },
      plugins = {
        options = {
          enabled = true,
          ruler = false,
          showcmd = false,
          laststatus = 0,
        },
        twilight = { enabled = false },
        gitsigns = { enabled = false },
        tmux = { enabled = false },
      },
    },
  },

  -- 🔇 Noice: Silencia popups repetitivos de "Validating..." e progresso em segundo plano do JDTLS
  {
    "folke/noice.nvim",
    opts = function(_, opts)
      opts.routes = opts.routes or {}
      table.insert(opts.routes, {
        filter = {
          event = "lsp",
          kind = "progress",
          cond = function(message)
            local title = vim.tbl_get(message.opts, "progress", "title") or ""
            local client = vim.tbl_get(message.opts, "progress", "client") or ""
            return client == "jdtls" or title:find("Validating") ~= nil
          end,
        },
        opts = { skip = true },
      })
    end,
  },

  -- 🌈 Rainbow Delimiters: Colorização hierárquica por profundidade de (), {}, []
  {
    "HiPhish/rainbow-delimiters.nvim",
    submodules = false,
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      local rainbow_delimiters = require("rainbow-delimiters")

      vim.g.rainbow_delimiters = {
        strategy = {
          [""] = rainbow_delimiters.strategy["global"],
          vim = rainbow_delimiters.strategy["local"],
        },
        query = {
          [""] = "rainbow-delimiters",
          lua = "rainbow-blocks",
        },
        priority = {
          [""] = 110,
          lua = 210,
        },
        highlight = {
          "RainbowDelimiterRed",
          "RainbowDelimiterYellow",
          "RainbowDelimiterBlue",
          "RainbowDelimiterOrange",
          "RainbowDelimiterGreen",
          "RainbowDelimiterViolet",
          "RainbowDelimiterCyan",
        },
      }
    end,
  },

  -- 🍿 Snacks: Indentação animada, Dimming e Smooth Scrolling amanteigado
  {
    "folke/snacks.nvim",
    opts = {
      scroll = {
        enabled = true,
        animate = {
          duration = { step = 15, total = 200 },
          easing = "linear",
        },
        spamming = 10,
      },
      dim = {
        enabled = true,
      },
      indent = {
        enabled = true,
        priority = 1,
        char = "│",
        only_scope = false,
        only_current = false,
        scope = {
          enabled = true,
          priority = 200,
          char = "│",
          underline = true, -- sublinha o início do escopo ativo (ex: class, método, if, loop)
        },
        chunk = {
          enabled = true,
          priority = 200,
          char = {
            corner_top = "╭",
            corner_bottom = "╰",
            horizontal = "─",
            vertical = "│",
            arrow = ">",
          },
        },
        animate = {
          enabled = vim.fn.has("nvim-0.10") == 1,
          style = "out",
          duration = {
            step = 15,
            total = 250,
          },
        },
      },
    },
  },

  -- 🔥 Smear Cursor (Fogo Moderado): Rastro laranja suave sem travar o terminal e sem cobrir o texto
  {
    "sphamba/smear-cursor.nvim",
    event = "VeryLazy",
    opts = {
      cursor_color = "#ff4000",
      time_interval = 17,
      particles_enabled = true,
      particles_over_text = false,
      particle_max_num = 80,
      particles_per_second = 150,
      particles_per_length = 15,
      particle_max_lifetime = 450,
      particle_gravity = -50,
      min_distance_emit_particles = 0,
      stiffness = 0.7,
      trailing_stiffness = 0.4,
      damping = 0.75,
      never_draw_over_target = true,
      hide_target_hack = true,
    },
  },

  -- 🪟 Mini Animate: Animações suaves de abertura, fechamento e redimensionamento de janelas/splits
  {
    "nvim-mini/mini.animate",
    event = "VeryLazy",
    opts = function()
      local animate = require("mini.animate")
      return {
        cursor = { enable = false }, -- já tratado pelo smear-cursor.nvim
        scroll = { enable = false }, -- já tratado pelo snacks.scroll
        resize = {
          enable = true,
          timing = animate.gen_timing.linear({ duration = 120, unit = "total" }),
        },
        open = {
          enable = true,
          timing = animate.gen_timing.linear({ duration = 120, unit = "total" }),
        },
        close = {
          enable = true,
          timing = animate.gen_timing.linear({ duration = 120, unit = "total" }),
        },
      }
    end,
  },

  -- ✨ Tiny Glimmer: Animações em tons de fogo ao copiar (yank), colar, desfazer, refazer e buscar
  {
    "rachartier/tiny-glimmer.nvim",
    event = "VeryLazy",
    priority = 10,
    opts = {
      disable_warnings = true,
      overwrite = {
        auto_map = true,
        yank = {
          enabled = true,
          default_animation = {
            name = "fade",
            settings = {
              from_color = "#ff4000",
              max_duration = 400,
              min_duration = 250,
            },
          },
        },
        paste = {
          enabled = true,
          default_animation = {
            name = "reverse_fade",
            settings = {
              from_color = "#ff8800",
              max_duration = 400,
              min_duration = 250,
            },
          },
          paste_mapping = "p",
          Paste_mapping = "P",
        },
        undo = {
          enabled = true,
          default_animation = {
            name = "fade",
            settings = {
              from_color = "#ff2200",
              max_duration = 400,
              min_duration = 300,
            },
          },
          undo_mapping = "u",
        },
        redo = {
          enabled = true,
          default_animation = {
            name = "fade",
            settings = {
              from_color = "#ffaa00",
              max_duration = 400,
              min_duration = 300,
            },
          },
          redo_mapping = "<c-r>",
        },
        search = {
          enabled = true,
          default_animation = {
            name = "pulse",
            settings = {
              from_color = "#ff5500",
              max_duration = 500,
              min_duration = 300,
            },
          },
          next_mapping = "n",
          prev_mapping = "N",
        },
      },
    },
  },

  -- 🔥 Power Mode: Combo estilo Guitar Hero + partículas + Fire Wall + Tema dinâmico por streak
  {
    "axsaucedo/neovim-power-mode",
    event = "VeryLazy",
    cmd = { "PowerPreset", "PowerWall" },
    opts = {
      particles = {
        preset = "rightburst",
        avoid_cursor = true,
      },
      combo = {
        enabled = true,
        position = "top-right",
        width = 24,
        height = 7,
        timeout = 8000,
        combo_box_disappear_seconds = 4,
        thresholds = { 10, 25, 50, 80, 120 },
        shake = true,
        exclamations = {
          "⚡ OVERDRIVE!",
          "🔥 BLAZING!",
          "🚀 HYPERDRIVE!",
          "💎 UNSTOPPABLE!",
          "✨ ASCENDED!",
          "👑 LEGENDARY!",
          "🌟 CELESTIAL!",
        },
        exclamation_interval = 10,
        exclamation_duration = 1500,
        level_colors = {
          [0] = { "#39ff14", 46 },
          [1] = { "#ffd700", 220 },
          [2] = { "#ff8800", 208 },
          [3] = { "#ff4000", 196 },
          [4] = { "#ff0055", 197 },
        },
      },
      fire_wall = {
        enabled = false,
        bottom_offset = 1,
        max_rows = 2,
      },
      shake = {
        mode = "none",
      },
      engine = {
        stop_delay = 8000,
      },
    },
    config = function(_, opts)
      require("power-mode").setup(opts)

      local last_level = 0
      local streak = 0
      local thresholds = { 10, 25, 50, 80, 120, 150, 180, 210, 250, 300 }
      vim.g.power_preset = vim.g.power_preset or "heaven"
      vim.g.power_ascended = false

      local function streak_to_level(s)
        local lvl = 0
        for i = 1, #thresholds do
          if s >= thresholds[i] then
            lvl = i
          end
        end
        return lvl
      end

      local presets = {
        fire = {
          smear_color = "#ff4000",
          levels = {
            [1] = {
              scheme = "tokyonight-night",
              fg = "#39ff14",
              bg = "#14261c",
              editor_bg = "#111a15",
              flash_bg = "#1e3d28",
              label = "⚡ LEVEL 1: OVERDRIVE (10+)",
            },
            [2] = {
              scheme = "tokyonight-storm",
              fg = "#ffd700",
              bg = "#2b2410",
              editor_bg = "#1c180e",
              flash_bg = "#473a15",
              label = "🌟 LEVEL 2: SUPER SAIYAN (25+)",
            },
            [3] = {
              scheme = "catppuccin-frappe",
              fg = "#ff8800",
              bg = "#2e1a0d",
              editor_bg = "#24130a",
              flash_bg = "#52280e",
              label = "🔥 LEVEL 3: ON FIRE (50+)",
            },
            [4] = {
              scheme = "catppuccin-mocha",
              fg = "#ff4000",
              bg = "#3d1208",
              editor_bg = "#290b05",
              flash_bg = "#611909",
              label = "☄️ LEVEL 4: SUPERNOVA (80+)",
              syntax = { keyword = "#ff5500", func = "#ffaa00", str = "#ffd700", type = "#ff7744" },
            },
            [5] = {
              scheme = "catppuccin-mocha",
              fg = "#ff0055",
              bg = "#420820",
              editor_bg = "#260513",
              flash_bg = "#660a30",
              label = "👑 LEVEL 5: SOLAR MAX (120+)",
              syntax = { keyword = "#ff0055", func = "#ff5588", str = "#ffcc00", type = "#ff33aa" },
            },
          },
        },
        heaven = {
          smear_color = "#00f5ff",
          levels = {
            [1] = {
              scheme = "tokyonight-night",
              fg = "#00f5ff",
              bg = "#0c222e",
              editor_bg = "#0a1721",
              flash_bg = "#12384d",
              label = "💎 LEVEL 1: NEON PULSE (10+)",
            },
            [2] = {
              scheme = "tokyonight-moon",
              fg = "#7aa2f7",
              bg = "#141c38",
              editor_bg = "#0f1429",
              flash_bg = "#1f2c59",
              label = "⚡ LEVEL 2: HYPERION (25+)",
            },
            [3] = {
              scheme = "catppuccin-macchiato",
              fg = "#c792ea",
              bg = "#241638",
              editor_bg = "#1a102b",
              flash_bg = "#3b215c",
              label = "🔮 LEVEL 3: ULTRAVIOLET (50+)",
            },
            [4] = {
              scheme = "catppuccin-mocha",
              fg = "#ff2cf1",
              bg = "#301036",
              editor_bg = "#210926",
              flash_bg = "#4f1459",
              label = "🌌 LEVEL 4: NEON HEAVEN (80+)",
              syntax = { keyword = "#ff2cf1", func = "#00f5ff", str = "#a6e3a1", type = "#c792ea" },
            },
            [5] = {
              scheme = "catppuccin-mocha",
              fg = "#38bdf8",
              bg = "#13293d",
              editor_bg = "#0d1e2e",
              flash_bg = "#1d496e",
              label = "🌈 LEVEL 5: AURORA BOREALIS (120+)",
              syntax = { keyword = "#38bdf8", func = "#00ffaa", str = "#a5fff6", type = "#c792ea" },
            },
            [6] = {
              scheme = "catppuccin-mocha",
              fg = "#a5f3fc",
              bg = "#1a2d47",
              editor_bg = "#122036",
              flash_bg = "#2b4d78",
              label = "✨ LEVEL 6: STARLIGHT (150+)",
              syntax = { keyword = "#a5f3fc", func = "#f5c2e7", str = "#e0f2fe", type = "#7dd3fc" },
            },
            [7] = {
              scheme = "catppuccin-mocha",
              fg = "#f5c2e7",
              bg = "#2d1d47",
              editor_bg = "#201433",
              flash_bg = "#4d2f78",
              label = "🪽 LEVEL 7: SERAPHIM (180+)",
              syntax = { keyword = "#f5c2e7", func = "#fff3b0", str = "#e0e7ff", type = "#00f5ff" },
            },
            [8] = {
              scheme = "catppuccin-mocha",
              fg = "#fde68a",
              bg = "#2e2747",
              editor_bg = "#211c33",
              flash_bg = "#52467a",
              label = "🌟 LEVEL 8: ASTRAL GOLD (210+)",
              syntax = { keyword = "#fde68a", func = "#7dd3fc", str = "#fffbeb", type = "#f5c2e7" },
            },
            [9] = {
              scheme = "catppuccin-mocha",
              fg = "#fef08a",
              bg = "#353052",
              editor_bg = "#26223b",
              flash_bg = "#5d548f",
              label = "💫 LEVEL 9: RADIANT HALO (250+)",
              syntax = { keyword = "#fef08a", func = "#00f5ff", str = "#ffffff", type = "#fbcfe8" },
            },
            [10] = {
              scheme = "catppuccin-mocha",
              fg = "#fff3b0",
              bg = "#2b2a40",
              editor_bg = "#1e1d30",
              flash_bg = "#4c4a6e",
              label = "👑 LEVEL 10: CELESTIAL SUPREME (300+)",
              syntax = { keyword = "#fff3b0", func = "#00f5ff", str = "#b4befe", type = "#f5c2e7" },
            },
          },
        },
        aero = {
          smear_color = "#38bdf8",
          transparent = true,
          levels = {
            [1] = {
              scheme = "tokyonight-night",
              fg = "#38bdf8",
              bg = "#0e2a42",
              editor_bg = "#0a1e30",
              flash_bg = "#164e78",
              label = "🫧 LEVEL 1: VISTA GLASS (10+)",
              syntax = { keyword = "#38bdf8", func = "#7dd3fc", str = "#a7f3d0", type = "#e0f7ff" },
            },
            [2] = {
              scheme = "tokyonight-moon",
              fg = "#00f5d4",
              bg = "#0d303d",
              editor_bg = "#09212b",
              flash_bg = "#135466",
              label = "💧 LEVEL 2: AQUA AERO (25+)",
              syntax = { keyword = "#00f5d4", func = "#38bdf8", str = "#bbf7d0", type = "#bae6fd" },
            },
            [3] = {
              scheme = "catppuccin-macchiato",
              fg = "#0ea5e9",
              bg = "#0f2e4a",
              editor_bg = "#0a1f33",
              flash_bg = "#17568a",
              label = "🪟 LEVEL 3: SKY GLOSS (50+)",
              syntax = { keyword = "#0ea5e9", func = "#2dd4bf", str = "#d9f99d", type = "#e0f2fe" },
            },
            [4] = {
              scheme = "catppuccin-mocha",
              fg = "#4ade80",
              bg = "#0f3338",
              editor_bg = "#0a2429",
              flash_bg = "#195c5e",
              label = "🌿 LEVEL 4: ECO EMERALD (80+)",
              syntax = { keyword = "#4ade80", func = "#38bdf8", str = "#fef08a", type = "#5eead4" },
            },
            [5] = {
              scheme = "catppuccin-mocha",
              fg = "#bae6fd",
              bg = "#13344f",
              editor_bg = "#0c2236",
              flash_bg = "#1f5a87",
              label = "🔮 LEVEL 5: CRYSTAL ORB (120+)",
              syntax = { keyword = "#bae6fd", func = "#00f5d4", str = "#e0f7ff", type = "#7dd3fc" },
            },
            [6] = {
              scheme = "catppuccin-mocha",
              fg = "#7dd3fc",
              bg = "#143852",
              editor_bg = "#0d2538",
              flash_bg = "#22638f",
              label = "💎 LEVEL 6: PRISM GLASS (150+)",
              syntax = { keyword = "#7dd3fc", func = "#5eead4", str = "#fef08a", type = "#ffffff" },
            },
            [7] = {
              scheme = "catppuccin-mocha",
              fg = "#00d4ff",
              bg = "#0e334d",
              editor_bg = "#092236",
              flash_bg = "#185c8a",
              label = "🌊 LEVEL 7: OCEAN BREEZE (180+)",
              syntax = { keyword = "#00d4ff", func = "#e0f7ff", str = "#a7f3d0", type = "#38bdf8" },
            },
            [8] = {
              scheme = "catppuccin-mocha",
              fg = "#2dd4bf",
              bg = "#103847",
              editor_bg = "#0a2630",
              flash_bg = "#1a6178",
              label = "🌈 LEVEL 8: AURORA VISTA (210+)",
              syntax = { keyword = "#2dd4bf", func = "#38bdf8", str = "#d9f99d", type = "#e0f7ff" },
            },
            [9] = {
              scheme = "catppuccin-mocha",
              fg = "#e0f7ff",
              bg = "#163d5c",
              editor_bg = "#0f2940",
              flash_bg = "#246699",
              label = "✨ LEVEL 9: PURE AERO (250+)",
              syntax = { keyword = "#e0f7ff", func = "#38bdf8", str = "#ffffff", type = "#00f5d4" },
            },
            [10] = {
              scheme = "catppuccin-mocha",
              fg = "#ffffff",
              bg = "#184466",
              editor_bg = "#0f2c45",
              flash_bg = "#2874ab",
              label = "🪟 LEVEL 10: WIN7 ULTIMATE GLASS (300+)",
              syntax = { keyword = "#e0f7ff", func = "#00c8ff", str = "#a7f3d0", type = "#ffffff" },
            },
          },
        },
      }

      local function hex_to_rgb(hex)
        hex = hex:gsub("#", "")
        return tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16)
      end

      local function lerp_hex(c1, c2, alpha)
        local r1, g1, b1 = hex_to_rgb(c1)
        local r2, g2, b2 = hex_to_rgb(c2)
        local r = math.floor(r1 + (r2 - r1) * alpha + 0.5)
        local g = math.floor(g1 + (g2 - g1) * alpha + 0.5)
        local b = math.floor(b1 + (b2 - b1) * alpha + 0.5)
        return string.format("#%02x%02x%02x", r, g, b)
      end

      local current_bg = "#1e1e2e"
      local anim_timer = vim.uv.new_timer()
      local pulse_timer = vim.uv.new_timer()

      local function stop_pulse()
        if pulse_timer then
          pulse_timer:stop()
        end
      end

      local function get_hl_fg_hex(name, fallback)
        local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
        if hl and hl.fg then
          return string.format("#%06x", hl.fg)
        end
        return fallback
      end

      local function start_celestial_pulse(t, is_max)
        stop_pulse()
        if not pulse_timer then
          return
        end
        local base_kw = (t.syntax and t.syntax.keyword) or get_hl_fg_hex("Keyword", t.fg)
        local base_fn = (t.syntax and t.syntax.func) or get_hl_fg_hex("Function", "#89b4fa")
        local base_str = (t.syntax and t.syntax.str) or get_hl_fg_hex("String", "#a6e3a1")
        local base_ty = (t.syntax and t.syntax.type) or get_hl_fg_hex("Type", "#f9e2af")
        local base_id = get_hl_fg_hex("Identifier", "#cdd6f4")

        local phase = 0
        pulse_timer:start(
          250,
          75,
          vim.schedule_wrap(function()
            if last_level <= 0 then
              stop_pulse()
              return
            end
            phase = phase + 0.16
            local alpha = (math.sin(phase) + 1) * 0.5
            local alpha2 = (math.sin(phase + 1.5) + 1) * 0.5
            local alpha3 = (math.sin(phase + 3.0) + 1) * 0.5

            -- ✨ Brilho radiante contínuo na janelinha do Combo sincronizado com o tema atual
            local combo_fg = is_max and lerp_hex("#fff3b0", "#00f5ff", alpha)
              or lerp_hex(t.fg, "#ffffff", alpha * 0.55)
            local combo_bg = lerp_hex(t.editor_bg, t.bg, alpha * 0.85)
            for lvl = 0, 4 do
              vim.api.nvim_set_hl(0, "PowerModeCombo" .. lvl, { fg = combo_fg, bg = combo_bg, bold = true })
            end

            if not is_max then
              -- ✨ Shimmer sutil e contínuo nas palavras do código (muda conforme o tema do nível)
              local kw = lerp_hex(base_kw, lerp_hex(t.fg, "#ffffff", 0.35), alpha * 0.28)
              local fn = lerp_hex(base_fn, lerp_hex(t.fg, "#ffffff", 0.40), alpha2 * 0.25)
              local st = lerp_hex(base_str, "#ffffff", alpha3 * 0.18)
              local ty = lerp_hex(base_ty, t.fg, alpha * 0.24)
              local id = lerp_hex(base_id, "#ffffff", alpha2 * 0.14)
              vim.api.nvim_set_hl(0, "Keyword", { fg = kw, bold = true })
              vim.api.nvim_set_hl(0, "@keyword", { fg = kw, bold = true })
              vim.api.nvim_set_hl(0, "Function", { fg = fn, bold = true })
              vim.api.nvim_set_hl(0, "@function", { fg = fn, bold = true })
              vim.api.nvim_set_hl(0, "String", { fg = st })
              vim.api.nvim_set_hl(0, "@string", { fg = st })
              vim.api.nvim_set_hl(0, "Type", { fg = ty })
              vim.api.nvim_set_hl(0, "@type", { fg = ty })
              vim.api.nvim_set_hl(0, "Identifier", { fg = id })
              vim.api.nvim_set_hl(0, "@variable", { fg = id })
              return
            end

            local is_aero = (vim.g.power_preset == "aero")
            local pulse_a = is_aero and "#e0f7ff" or "#fff3b0"
            local pulse_b = is_aero and "#00c8ff" or "#00f5ff"
            local fg = lerp_hex(pulse_a, pulse_b, alpha)
            local chrome_bg = is_aero and "NONE" or t.editor_bg
            vim.api.nvim_set_hl(0, "NeoTreeWinSeparator", { fg = fg, bg = chrome_bg })
            vim.api.nvim_set_hl(0, "WinSeparator", { fg = fg })
            vim.api.nvim_set_hl(0, "FloatBorder", { fg = fg, bg = chrome_bg })
            vim.api.nvim_set_hl(0, "StatusLine", { fg = fg, bg = is_aero and "NONE" or t.bg, bold = true })
            vim.api.nvim_set_hl(0, "CursorLineNr", { fg = fg, bg = t.bg, bold = true })
            vim.api.nvim_set_hl(0, "SnacksIndentScope", { fg = fg })

            -- ✨ Brilho estelar/cristalino contínuo nas letras e sintaxe durante o nível final
            local text_fg = lerp_hex("#cdd6f4", "#ffffff", alpha)
            local fn_fg = lerp_hex(pulse_b, is_aero and "#00f5d4" or "#f5c2e7", alpha)
            local str_fg = lerp_hex(is_aero and "#a7f3d0" or "#b4befe", "#a6f7ff", alpha)
            local type_fg = lerp_hex(is_aero and "#38bdf8" or "#f5c2e7", pulse_a, alpha)
            vim.api.nvim_set_hl(0, "Normal", { fg = text_fg, bg = chrome_bg })
            vim.api.nvim_set_hl(0, "Keyword", { fg = fg, bold = true })
            vim.api.nvim_set_hl(0, "@keyword", { fg = fg, bold = true })
            vim.api.nvim_set_hl(0, "Function", { fg = fn_fg, bold = true })
            vim.api.nvim_set_hl(0, "@function", { fg = fn_fg, bold = true })
            vim.api.nvim_set_hl(0, "String", { fg = str_fg })
            vim.api.nvim_set_hl(0, "@string", { fg = str_fg })
            vim.api.nvim_set_hl(0, "Type", { fg = type_fg })
            vim.api.nvim_set_hl(0, "@type", { fg = type_fg })
          end)
        )
      end

      local function paint_chrome(bg, fg, line_bg, visual_bg, transparent)
        local target_bg = transparent and "NONE" or bg
        for _, name in ipairs({
          "Normal",
          "NormalNC",
          "SignColumn",
          "EndOfBuffer",
          "NormalFloat",
          "NeoTreeNormal",
          "NeoTreeNormalNC",
          "NeoTreeEndOfBuffer",
        }) do
          vim.api.nvim_set_hl(0, name, { bg = target_bg })
        end
        for lvl = 0, 4 do
          vim.api.nvim_set_hl(0, "PowerModeCombo" .. lvl, { fg = fg, bg = line_bg, bold = true })
        end
        vim.api.nvim_set_hl(0, "NeoTreeWinSeparator", { fg = fg, bg = target_bg })
        vim.api.nvim_set_hl(0, "CursorLine", { bg = line_bg })
        vim.api.nvim_set_hl(0, "LineNr", { fg = fg, bg = target_bg })
        vim.api.nvim_set_hl(0, "CursorLineNr", { fg = "#ffffff", bg = line_bg, bold = true })
        vim.api.nvim_set_hl(0, "WinSeparator", { fg = fg })
        vim.api.nvim_set_hl(0, "FloatBorder", { fg = fg, bg = target_bg })
        vim.api.nvim_set_hl(0, "StatusLine", { fg = fg, bg = transparent and "NONE" or line_bg, bold = true })
        vim.api.nvim_set_hl(0, "Visual", { bg = visual_bg })
        vim.api.nvim_set_hl(0, "SnacksIndentScope", { fg = fg })
        vim.api.nvim_set_hl(0, "MatchParen", { bg = line_bg, fg = fg, bold = true, underline = true })
      end

      local function animate_transition(from_bg, peak_bg, to_bg, fg, line_bg, on_done, transparent)
        if anim_timer then
          anim_timer:stop()
        end
        local step = 0
        local total = 10
        if anim_timer then
          anim_timer:start(
            0,
            22,
            vim.schedule_wrap(function()
              step = step + 1
              local bg
              if step <= 3 then
                bg = lerp_hex(from_bg, peak_bg, step / 3)
              else
                bg = lerp_hex(peak_bg, to_bg, (step - 3) / (total - 3))
              end
              current_bg = bg
              paint_chrome(bg, fg, line_bg, peak_bg, transparent and step >= total)
              if step >= total then
                anim_timer:stop()
                if on_done then
                  on_done()
                end
              end
            end)
          )
        end
      end

      local pm_particles = require("power-mode.particles")
      local pm_config = require("power-mode.config")
      local pm_fire_wall = require("power-mode.fire_wall")
      local guitar_hero = require("config.guitar_hero")
      local fire_wall_hd = require("config.fire_wall_hd")
      local equalizer_hd = require("config.equalizer_hd")
      local current_fx_heaven = nil
      local shock_ns = vim.api.nvim_create_namespace("PowerModeShockwave")
      vim.g.power_wall_mode = vim.g.power_wall_mode or "off"

      local eq_fg = (vim.g.power_preset == "heaven") and "#00f5ff" or "#ff4000"
      local eq_bg = "#1e1e2e"

      local function sync_kitty(fg, bg)
        if not vim.env.KITTY_WINDOW_ID or vim.fn.executable("kitty") ~= 1 then
          return
        end
        if not fg then
          pcall(vim.system, { "kitty", "@", "set-colors", "--reset" })
          return
        end
        pcall(vim.system, {
          "kitty",
          "@",
          "set-colors",
          "active_border_color=" .. fg,
          "active_tab_background=" .. fg,
          "cursor=" .. fg,
          "background=" .. bg,
        })
      end

      local function level_up_shockwave(fg, flash_bg)
        pcall(function()
          require("beacon").highlight_cursor()
        end)
        local buf = vim.api.nvim_get_current_buf()
        local win = vim.api.nvim_get_current_win()
        if not vim.api.nvim_buf_is_valid(buf) or vim.bo[buf].buftype ~= "" then
          return
        end

        -- Tremor horizontal suave (~110ms) sem mexer na linha/scroll para não atrapalhar a digitação
        local orig_fc = vim.wo[win].foldcolumn
        local jolt_seq = { "1", "0", "1", orig_fc }
        for idx, val in ipairs(jolt_seq) do
          vim.defer_fn(function()
            if vim.api.nvim_win_is_valid(win) then
              pcall(function()
                vim.wo[win].foldcolumn = val
              end)
            end
          end, (idx - 1) * 28)
        end
        local top = vim.fn.line("w0") - 1
        local bot = vim.fn.line("w$") - 1
        local center = vim.api.nvim_win_get_cursor(0)[1] - 1
        local max_dist = math.max(center - top, bot - center, 1)

        vim.api.nvim_set_hl(0, "PowerModeSweepCore", { bg = flash_bg, fg = "#ffffff", bold = true })
        vim.api.nvim_set_hl(0, "PowerModeSweepEdge", { bg = lerp_hex(flash_bg, current_bg, 0.55), fg = fg })

        local step = 0
        local stride = math.max(1, math.ceil(max_dist / 8))
        local sweep_timer = vim.uv.new_timer()
        if not sweep_timer then
          return
        end

        sweep_timer:start(
          0,
          20,
          vim.schedule_wrap(function()
            if not vim.api.nvim_buf_is_valid(buf) then
              sweep_timer:stop()
              sweep_timer:close()
              return
            end
            for i = 0, stride - 1 do
              local dist = step + i
              if dist <= max_dist then
                local targets = (dist == 0) and { center } or { center - dist, center + dist }
                local hl = (dist <= 2) and "PowerModeSweepCore" or "PowerModeSweepEdge"
                for _, r in ipairs(targets) do
                  if r >= top and r <= bot then
                    local ok, mark_id = pcall(vim.api.nvim_buf_set_extmark, buf, shock_ns, r, 0, {
                      line_hl_group = hl,
                      priority = 250,
                    })
                    if ok and mark_id then
                      vim.defer_fn(function()
                        if vim.api.nvim_buf_is_valid(buf) then
                          pcall(vim.api.nvim_buf_del_extmark, buf, shock_ns, mark_id)
                        end
                      end, 110)
                    end
                  end
                end
              end
            end
            step = step + stride
            if step > max_dist then
              sweep_timer:stop()
              sweep_timer:close()
            end
          end)
        )
      end

      local function apply_fx_mode(is_heaven)
        local is_aero = (vim.g.power_preset == "aero")
        local fx_id = is_aero and "aero" or (is_heaven and "heaven" or "fire")
        if current_fx_heaven == fx_id then
          return
        end
        current_fx_heaven = fx_id
        pcall(function()
          require("smear_cursor").setup({
            cursor_color = is_aero and "#38bdf8" or (is_heaven and "#00f5ff" or "#ff4000"),
            particle_gravity = is_aero and -15 or (is_heaven and 5 or -50),
          })
        end)
        pcall(function()
          local target_mode = (is_heaven or is_aero) and "stars" or "rightburst"
          if pm_particles.get_mode() ~= target_mode then
            pm_particles.set_mode(target_mode)
          end
        end)
      end

      local function apply_level(level)
        if level == last_level then
          return
        end
        local leveled_up = level > last_level
        local from_bg = current_bg
        last_level = level

        if level <= 0 then
          stop_pulse()
          equalizer_hd.cool_down()
          fire_wall_hd.cool_down()
          guitar_hero.close()
          local is_heaven_preset = (vim.g.power_preset == "heaven")
          eq_fg = is_heaven_preset and "#00f5ff" or "#ff4000"
          eq_bg = "#1e1e2e"
          vim.g.power_ascended = false
          sync_kitty(nil, nil)
          equalizer_hd.set_theme(is_heaven_preset, eq_bg, eq_fg, 0)
          fire_wall_hd.set_theme(is_heaven_preset, eq_bg, eq_fg, 0)
          guitar_hero.set_theme(is_heaven_preset, eq_bg, eq_fg, 0, 0)
          animate_transition(from_bg, from_bg, "#1e1e2e", "#cdd6f4", "#313244", function()
            current_bg = "#1e1e2e"
            pcall(vim.cmd.colorscheme, "catppuccin-mocha")
            apply_fx_mode(is_heaven_preset)
          end)
          return
        end

        local preset_name = vim.g.power_preset
        local t
        local phase_title = preset_name
        local is_aero = (preset_name == "aero")
        local is_heaven_now = is_aero or (preset_name == "heaven") or (preset_name == "fire" and level >= 6)
        local is_transparent = is_aero and true or false
        if preset_name == "fire" and level >= 6 then
          vim.g.power_ascended = true
          t = presets.heaven.levels[math.min(level - 5, 5)]
          phase_title = "fire → heaven"
        else
          vim.g.power_ascended = false
          local active = presets[preset_name] or presets.heaven
          t = active.levels[math.min(level, #active.levels)]
        end

        pcall(vim.cmd.colorscheme, t.scheme)
        eq_fg = t.fg
        eq_bg = t.editor_bg
        equalizer_hd.set_theme(is_heaven_now, t.editor_bg, t.fg, level)
        fire_wall_hd.set_theme(is_heaven_now, t.editor_bg, t.fg, level)
        guitar_hero.set_theme(is_heaven_now, t.editor_bg, t.fg, level, streak)
        if t.syntax then
          vim.api.nvim_set_hl(0, "Keyword", { fg = t.syntax.keyword, bold = true })
          vim.api.nvim_set_hl(0, "@keyword", { fg = t.syntax.keyword, bold = true })
          vim.api.nvim_set_hl(0, "Function", { fg = t.syntax.func, bold = true })
          vim.api.nvim_set_hl(0, "@function", { fg = t.syntax.func, bold = true })
          vim.api.nvim_set_hl(0, "String", { fg = t.syntax.str })
          vim.api.nvim_set_hl(0, "@string", { fg = t.syntax.str })
          vim.api.nvim_set_hl(0, "Type", { fg = t.syntax.type })
          vim.api.nvim_set_hl(0, "@type", { fg = t.syntax.type })
        end
        apply_fx_mode(is_heaven_now, t.fg, t.editor_bg)
        sync_kitty(t.fg, t.editor_bg)

        if leveled_up then
          vim.notify(t.label, vim.log.levels.INFO, { title = "Power Mode (" .. phase_title .. ")" })
          level_up_shockwave(t.fg, t.flash_bg)
          animate_transition(from_bg, t.flash_bg, t.editor_bg, t.fg, t.bg, function()
            start_celestial_pulse(t, level >= 10)
          end, is_transparent)
        else
          current_bg = t.editor_bg
          paint_chrome(t.editor_bg, t.fg, t.bg, t.flash_bg, is_transparent)
          start_celestial_pulse(t, level >= 10)
        end
      end

      local function set_preset(name)
        local order = { "heaven", "aero", "fire" }
        if not name or name == "" then
          local cur = vim.g.power_preset
          for i, p in ipairs(order) do
            if p == cur then
              name = order[(i % #order) + 1]
              break
            end
          end
          name = name or "heaven"
        end
        if not presets[name] then
          vim.notify("Preset inválido: use 'heaven', 'aero' ou 'fire'", vim.log.levels.WARN)
          return
        end
        vim.g.power_preset = name
        local is_heaven_now = (name == "heaven") or (name == "aero") or (name == "fire" and last_level >= 6)
        apply_fx_mode(is_heaven_now)
        equalizer_hd.set_theme(is_heaven_now, eq_bg, eq_fg, last_level)
        fire_wall_hd.set_theme(is_heaven_now, eq_bg, eq_fg, last_level)
        guitar_hero.set_theme(is_heaven_now, eq_bg, eq_fg, last_level, streak)
        if last_level > 0 then
          local cur = last_level
          last_level = 0
          apply_level(cur)
        elseif name == "aero" then
          -- Aplica transparência Aero Glass imediata mesmo no nível 0
          paint_chrome("#0a1e30", "#38bdf8", "#0e2a42", "#164e78", true)
        else
          pcall(vim.cmd.colorscheme, "catppuccin-mocha")
        end
        local icon = (name == "aero") and "🫧" or ((name == "heaven") and "✨" or "🔥")
        vim.notify(icon .. " Power Mode Preset: " .. name:upper(), vim.log.levels.INFO, { title = "Power Mode" })
      end

      vim.api.nvim_create_user_command("PowerPreset", function(cmd)
        set_preset(cmd.args)
      end, {
        nargs = "?",
        complete = function()
          return { "heaven", "aero", "fire" }
        end,
        desc = "Alterna preset do Power Mode (heaven / aero / fire)",
      })

      vim.keymap.set("n", "<leader>uP", function()
        set_preset()
      end, { desc = "Toggle Power Mode Preset (Heaven / Aero / Fire)" })

      local function set_wall_mode(mode)
        local order = { "firewall", "equalizer", "guitarhero", "off" }
        if not mode or mode == "" then
          local cur = vim.g.power_wall_mode
          for i, m in ipairs(order) do
            if m == cur then
              mode = order[(i % #order) + 1]
              break
            end
          end
          mode = mode or "firewall"
        end
        if mode ~= "firewall" and mode ~= "equalizer" and mode ~= "guitarhero" and mode ~= "off" then
          vim.notify("Modo inválido: use 'firewall', 'equalizer', 'guitarhero' ou 'off'", vim.log.levels.WARN)
          return
        end
        vim.g.power_wall_mode = mode
        local is_heaven = (vim.g.power_preset == "heaven") or (vim.g.power_ascended == true)
        if mode == "firewall" then
          equalizer_hd.close()
          guitar_hero.close()
          pm_config.get().fire_wall.enabled = false
          pcall(pm_fire_wall.clear)
          fire_wall_hd.ignite(math.max(last_level, 2), streak, is_heaven, eq_bg, eq_fg)
          vim.notify("🔥 Rodapé: FIREWALL HD", vim.log.levels.INFO, { title = "Power Mode" })
        elseif mode == "equalizer" then
          fire_wall_hd.close()
          guitar_hero.close()
          pm_config.get().fire_wall.enabled = false
          pcall(pm_fire_wall.clear)
          equalizer_hd.pulse(math.max(last_level, 3), streak, is_heaven, eq_bg, eq_fg)
          vim.notify("🎵 Rodapé: EQUALIZER HD", vim.log.levels.INFO, { title = "Power Mode" })
        elseif mode == "guitarhero" then
          fire_wall_hd.close()
          equalizer_hd.close()
          pm_config.get().fire_wall.enabled = false
          pcall(pm_fire_wall.clear)
          guitar_hero.hit("q", is_heaven, eq_bg, eq_fg, last_level, streak)
          guitar_hero.hit("p", is_heaven, eq_bg, eq_fg, last_level, streak)
          vim.notify("🎸 Rodapé: GUITAR HERO", vim.log.levels.INFO, { title = "Power Mode" })
        else
          fire_wall_hd.close()
          equalizer_hd.close()
          guitar_hero.close()
          pm_config.get().fire_wall.enabled = false
          pcall(pm_fire_wall.clear)
          vim.notify("🚫 Rodapé: OFF", vim.log.levels.INFO, { title = "Power Mode" })
        end
      end

      vim.api.nvim_create_user_command("PowerWall", function(cmd)
        set_wall_mode(cmd.args)
      end, {
        nargs = "?",
        complete = function()
          return { "firewall", "equalizer", "guitarhero", "off" }
        end,
        desc = "Alterna efeito de rodapé (firewall / equalizer / guitarhero / off)",
      })

      vim.keymap.set("n", "<leader>uF", function()
        set_wall_mode()
      end, { desc = "Alternar Rodapé Power Mode (Firewall / Equalizer / Guitar Hero / Off)" })

      -- Aplica o modo visual inicial (padrão: heaven)
      apply_fx_mode(vim.g.power_preset == "heaven")

      -- Impede o neovim-power-mode de zerar o combo/fire_wall ao apertar <Esc>
      pcall(vim.api.nvim_clear_autocmds, { group = "PowerMode", event = "InsertLeave" })

      local timer = vim.uv.new_timer()
      local group = vim.api.nvim_create_augroup("PowerModeStreakTheme", { clear = true })
      local last_activity = 0
      local theme_timeout_ms = 8000

      local function refresh_timer()
        last_activity = vim.uv.now()
        if streak > 0 and timer then
          timer:stop()
          timer:start(
            1000,
            1000,
            vim.schedule_wrap(function()
              if (vim.uv.now() - last_activity) >= theme_timeout_ms then
                streak = 0
                apply_level(0)
                timer:stop()
              end
            end)
          )
        end
      end

      vim.api.nvim_create_autocmd("InsertCharPre", {
        group = group,
        callback = function()
          local char = vim.v.char
          streak = streak + 1
          local lvl = streak_to_level(streak)
          vim.schedule(function()
            local is_heaven = (vim.g.power_preset == "heaven") or (vim.g.power_ascended == true)
            if vim.g.power_wall_mode == "equalizer" then
              equalizer_hd.pulse(lvl, streak, is_heaven, eq_bg, eq_fg)
            elseif vim.g.power_wall_mode == "firewall" then
              fire_wall_hd.ignite(lvl, streak, is_heaven, eq_bg, eq_fg)
            elseif vim.g.power_wall_mode == "guitarhero" then
              guitar_hero.hit(char, is_heaven, eq_bg, eq_fg, lvl, streak)
            end
            if lvl > last_level then
              apply_level(lvl)
            end
            refresh_timer()
          end)
        end,
      })

      -- Mantém o streak e o tema vivos enquanto estiver editando/navegando no Normal mode após apertar <Esc>
      vim.api.nvim_create_autocmd({ "TextChanged", "CursorMoved" }, {
        group = group,
        callback = function()
          if streak > 0 then
            last_activity = vim.uv.now()
          end
        end,
      })

      -- Auto-scroll acima da zona de perigo do fire_wall (inclusive no EOF, onde scrolloff nativo para de agir)
      local fw_cfg = opts.fire_wall or {}
      local fw_danger_zone = (fw_cfg.max_rows or 5) + (fw_cfg.bottom_offset or 1)

      local function keep_cursor_above_fire_wall()
        if vim.api.nvim_win_get_config(0).relative ~= "" or vim.bo.buftype ~= "" then
          return
        end
        if vim.fn.line("$") <= 1 then
          return
        end

        local ok_fw, fw = pcall(require, "power-mode.fire_wall")
        if not (ok_fw and type(fw.is_idle) == "function" and not fw.is_idle()) then
          return
        end

        local ok_combo, combo = pcall(require, "power-mode.combo")
        if ok_combo and type(combo.get_level) == "function" and combo.get_level() < 2 then
          return
        end

        local cur_line = vim.fn.line(".")
        local pos = vim.fn.screenpos(0, cur_line, vim.fn.col("."))
        local row = pos and pos.row or 0
        local limit = vim.o.lines - fw_danger_zone
        if row > 0 and row >= limit then
          local delta = row - (limit - 1)
          if delta > 0 then
            local view = vim.fn.winsaveview()
            local new_topline = math.min(view.topline + delta, cur_line)
            if new_topline > view.topline then
              vim.fn.winrestview({ topline = new_topline })
            end
          end
        end
      end

      vim.api.nvim_create_autocmd({ "CursorMovedI", "TextChangedI", "CursorMoved" }, {
        group = group,
        callback = keep_cursor_above_fire_wall,
      })
    end,
  },

  -- 🌧️ Cellular Automaton: Efeito Físico de Chuva de Código, Gravidade e Game of Life (com Toggle Inteligente)
  {
    "eandrju/cellular-automaton.nvim",
    cmd = "CellularAutomaton",
    keys = function()
      local function toggle(anim)
        local ok, manager = pcall(require, "cellular-automaton.manager")
        if ok and manager then
          local _, in_prog = debug.getupvalue(manager.clean, 1)
          if in_prog then
            manager.clean()
            return
          end
        end
        require("cellular-automaton").start_animation(anim)
      end

      return {
        {
          "<leader>ur",
          function()
            toggle("make_it_rain")
          end,
          desc = "Toggle Make It Rain (Chuva de Código)",
        },
        {
          "<leader>ug",
          function()
            toggle("game_of_life")
          end,
          desc = "Toggle Game of Life (Células Vivas)",
        },
        {
          "<leader>us",
          function()
            toggle("scramble")
          end,
          desc = "Toggle Scramble (Glitch Matrix)",
        },
      }
    end,
  },

  -- 🚨 Beacon: Flash de radar / sonar neon ao dar grandes saltos ou trocar de janela
  {
    "DanilaMihailov/beacon.nvim",
    event = "BufReadPost",
    opts = {
      enable = true,
      size = 35,
      fade = true,
      speed = 2,
      minimal_jump = 10,
      show_jumps = true,
      focus_gained = true,
    },
  },
}

