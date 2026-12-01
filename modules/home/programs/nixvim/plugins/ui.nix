{
  programs.nixvim.plugins = {
    smear-cursor = {
      enable = true;
      settings = {
        stiffness = 0.5;
        trailing_stiffness = 0.5;
        damping = 0.67;
        matrix_pixel_threshold = 0.5;
      };
    };
    web-devicons.enable = true;
    noice.enable = true;
    notify = {
      enable = true;
      settings = {
        background_colour = "#32302F";
        level = "warn";
      };
    };
    gitsigns = {
      enable = true;
    };
    trouble.enable = true;
    indent-blankline.enable = true;
    colorizer.enable = true;
    lualine = {
      enable = true;
      settings = {
        options.disabled_filetypes.statusline = [
          "dashboard"
          "alpha"
          "neo-tree"
        ];
        alwaysDivideMiddle = true;
        globalstatus = true;
        ignoreFocus = ["neo-tree"];
        extensions = ["fzf"];
        theme = "auto";
        componentSeparators = {
          left = "|";
          right = "|";
        };
        sectionSeparators = {
          left = "█"; # 
          right = "█"; # 
        };
        sections = {
          lualine_a = ["mode"];
          lualine_b = ["branch" "diff" "diagnostics"];
          lualine_c = ["filename"];
          lualine_x = [
            {
              __unkeyed-1.__raw = ''
                function()
                  local wc = vim.fn.wordcount()
                  if wc.visual_words then
                    return wc.visual_words .. " words (sel)"
                  end
                  return wc.words .. " words"
                end
              '';
              cond.__raw = ''
                function()
                  local ft = vim.bo.filetype
                  return ft == "markdown" or ft == "text" or ft == "tex" or ft == "typ" or ft == "typst"
                end
              '';
            }
            "filetype"
          ];
          lualine_y = ["progress"];
          lualine_z = [''" " .. os.date("%R")''];
        };
      };
    };
  };
}
