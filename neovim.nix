{
  symlinkJoin,
  neovim-unwrapped,
  makeBinaryWrapper,
  vimPlugins,
  runCommand,
  lib,
  pkgs,
  inputs ? null,
  plugin_srcs ? {},
  plugin_revs ? {},
}: let
  extraPlugins = import ./nix/plugins-extra.nix {
    inherit lib;
    vimUtils = pkgs.vimUtils;
    plugin_srcs = plugin_srcs;
    plugin_revs = plugin_revs;
  };

  miniNvim = pkgs.vimUtils.buildVimPlugin {
    pname = "mini.nvim";
    version = "0.18.0";
    src = pkgs.fetchFromGitHub {
      owner = "nvim-mini";
      repo = "mini.nvim";
      tag = "v0.18.0";
      hash = "sha256-kCcyl4KUEY51UeGYmvuLD1hswWbwKhHGUt/0XLbPuUw=";
    };
  };

  renderMarkdownNvim = pkgs.vimUtils.buildVimPlugin {
    pname = "render-markdown.nvim";
    version = "8.14.0";
    src = pkgs.fetchFromGitHub {
      owner = "MeanderingProgrammer";
      repo = "render-markdown.nvim";
      tag = "v8.14.0";
      hash = "sha256-pG8lAo4qucIu+gAwrEaK79VkDFTLcuuPBYhq3sg951E=";
    };
  };

  collectDeps = plugin:
    lib.unique ([plugin] ++ lib.concatMap collectDeps (plugin.dependencies or []));

  # Merge nvim-treesitter + all 600+ grammar/query derivations into one directory
  # so Neovim does not scan hundreds of separate packpath entries on startup.
  treesitterAll = symlinkJoin {
    name = "nvim-treesitter-all";
    paths = collectDeps vimPlugins.nvim-treesitter.withAllGrammars;
  };

  # Plugins that must be available immediately at startup (lazy = false).
  startPlugins =
    (with vimPlugins; [
      oil-nvim
      transparent-nvim
      tokyonight-nvim
    ])
    ++ [
      miniNvim
      treesitterAll
    ]
    ++ lib.optional (inputs != null && inputs ? entropia-nvim)
      inputs.entropia-nvim.packages.${pkgs.stdenv.hostPlatform.system}.default
    ++ extraPlugins;

  allStartPlugins = lib.unique (lib.concatMap collectDeps startPlugins);

  # Plugins loaded on demand via `:packadd <name>` in lua/senoshy/nix.lua.
  # Attribute names match the module filenames under lua/senoshy/plugins/.
  optPluginSpecs = with vimPlugins; {
    autopairs = [nvim-autopairs];
    blink = [blink-cmp friendly-snippets];
    clangd-extensions = [clangd_extensions-nvim];
    conform = [conform-nvim];
    cord-nvim = [cord-nvim];
    crates = [crates-nvim];
    dap = [
      nvim-dap
      nvim-dap-ui
      nvim-dap-virtual-text
      nvim-dap-python
      one-small-step-for-vimkind
    ];
    diffview = [diffview-nvim];
    dropbar = [dropbar-nvim];
    fidget = [fidget-nvim];
    fzf = [fzf-lua];
    gitsigns = [gitsigns-nvim];
    grug-far = [grug-far-nvim];
    harpoon = [harpoon2];
    lazydev = [lazydev-nvim];
    lint = [nvim-lint];
    neogit = [neogit plenary-nvim diffview-nvim fzf-lua];
    neotest = [
      neotest
      neotest-python
      neotest-rust
      FixCursorHold-nvim
    ];
    overseer = [overseer-nvim];
    persistence = [persistence-nvim];
    render-markdown = [renderMarkdownNvim];
    rustaceanvim = [rustaceanvim];
    tiny-code-action = [tiny-code-action-nvim plenary-nvim fzf-lua];
    todo-comments = [todo-comments-nvim plenary-nvim];
    treesitter-context = [nvim-treesitter-context];
    treesitter-textobjects = [nvim-treesitter-textobjects];
    trouble = [trouble-nvim];
    which-key = [which-key-nvim];
  };

  startAndTreesitterDeps =
    allStartPlugins ++ collectDeps vimPlugins.nvim-treesitter.withAllGrammars;

  mkOptPack = name: ps: let
    all = lib.subtractLists startAndTreesitterDeps (lib.unique (lib.concatMap collectDeps ps));
  in
    if builtins.length all == 1
    then builtins.head all
    else
      symlinkJoin {
        name = "nvim-opt-${name}";
        paths = all;
      };

  optPacks = lib.mapAttrs mkOptPack optPluginSpecs;

  extraPackages = import ./nix/bin.nix {inherit pkgs inputs;};

  packpath = runCommand "nvim-packpath" {} ''
    mkdir -p $out/pack/nix/start $out/pack/nix/opt
    ${lib.concatMapStringsSep "\n" (
        plugin: "ln -sf ${plugin} $out/pack/nix/start/${lib.getName plugin}"
      )
      allStartPlugins}
    ${lib.concatStringsSep "\n" (
        lib.mapAttrsToList (
          name: pack: "ln -sf ${pack} $out/pack/nix/opt/${name}"
        )
        optPacks
      )}
  '';
in
  symlinkJoin {
    name = "neovim-custom";
    paths = [neovim-unwrapped];
    nativeBuildInputs = [makeBinaryWrapper];

    propagatedBuildInputs = extraPackages;

    postBuild = ''
      wrapProgram $out/bin/nvim \
        --prefix PATH : ${lib.makeBinPath extraPackages} \
        --add-flag --cmd \
        --add-flag 'lua vim.opt.packpath:prepend("${packpath}"); vim.opt.rtp:prepend("${./.}"); vim.g.nix_managed = true' \
        --add-flag -u \
        --add-flag ${./init.lua}
    '';

    passthru = {
      inherit packpath;
      unwrapped = neovim-unwrapped;
    };
  }
