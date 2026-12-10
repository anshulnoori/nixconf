_: {
  flake.modules.homeManager.base = {
    pkgs,
    lib,
    ...
  }: {
    programs.nvf.settings.vim = {
      startPlugins = [
        (pkgs.vimUtils.buildVimPlugin {
          pname = "vim-nand2tetris-syntax";
          version = "0-unstable-2017-10-26";
          src = pkgs.fetchFromGitHub {
            owner = "sevko";
            repo = "vim-nand2tetris-syntax";
            rev = "f5d43604fc5f36a533bbf9e0cede09701f6b6c5a";
            hash = "sha256-lua+XdVohOG6lUSP5inHEUpUwlVTP6zsKLJagMnGZYs=";
          };
          postPatch = "rm -r ftdetect readme_docs";
        })
      ];

      filetype.extension = {
        hdl = "hdl";
        tst = "hdltst";
        jack = "jack";
        vm = "hack_vm";
        asm = lib.generators.mkLuaInline ''
          function(path, bufnr)
            for _, line in ipairs(vim.api.nvim_buf_get_lines(bufnr, 0, 50, false)) do
              if line:find("nand2tetris") or line:match("^%s*@[%w_.$:]+%s*$") or line:match("^%s*[AMD]+%s*=") then
                return "hack_asm"
              end
            end
            return require("vim.filetype.detect").asm(path, bufnr)
          end
        '';
      };

      luaConfigRC.nand2tetris = ''
        vim.api.nvim_create_autocmd("FileType", {
          pattern = { "hdl", "hdltst", "hack_asm", "hack_vm", "jack" },
          callback = function(args)
            local bo = vim.bo[args.buf]
            bo.commentstring = "// %s"
            if args.match == "hdl" or args.match == "hdltst" then
              bo.makeprg = "HardwareSimulator %:p:r.tst"
              bo.errorformat = "In HDL file %f\\, Line %l\\, %m,%+G%.%#"
            end
          end,
        })
      '';
    };
  };
}
