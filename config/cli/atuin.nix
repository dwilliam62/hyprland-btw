{...}: {
  programs.atuin = {
    enable = true;
    enableBashIntegration = true;
    enableZshIntegration = true;
    enableFishIntegration = true;
    flags = [
      "--disable-up-arrow"
    ];
    settings = {
      auto_sync = false;
      sync_frequency = "5m";
      search_mode = "fuzzy";
      filter_mode = "global";
      filter_mode_shell_up_key_binding = "directory";
      style = "compact";
      inline_height = 20;
      show_preview = true;
      show_help = true;
      exit_mode = "return-original";
      history_filter = [
        "^secret"
        "^export .*KEY"
        "^export .*TOKEN"
        "^export .*SECRET"
      ];
    };
  };
}
