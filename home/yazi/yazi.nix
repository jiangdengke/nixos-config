{
  # 仅覆盖相对默认值的增量设置，升级 Yazi 时自动继承上游默认 open/opener 规则。
  mgr = {
    ratio = [
      2
      3
      5
    ];
    scrolloff = 5;
    show_hidden = true;
    show_symlink = true;
    sort_by = "natural";
    sort_dir_first = true;
    title_format = "Yazi: {cwd}";
  };

  preview = {
    max_width = 2000;
    max_height = 2000;
    tab_size = 2;
    wrap = "yes";
  };

  # 启用 git 状态插件（与 default.nix 中的 yaziPlugins.git 配套）。
  plugin.prepend_fetchers = [
    {
      url = "*";
      run = "git";
      group = "git";
    }
    {
      url = "*/";
      run = "git";
      group = "git";
    }
  ];
}
