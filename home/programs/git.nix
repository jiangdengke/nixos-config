{
  pkgs,
  ...
}: {
  home.packages = [pkgs.gh];

  programs.git = {
    enable = true;

    ignores = [
      ".direnv/"
      "result"
      "result-*"
      ".DS_Store"
    ];

    settings = {
      user.name = "jiangdengke";
      user.email = "jiang1728439852@gmail.com";
      init.defaultBranch = "main";
      pull.rebase = true;
      diff.colorMoved = "default";
      rerere.enable = true;
    };
  };

  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = {
      navigate = true;
      line-numbers = true;
      side-by-side = false;
    };
  };
}
