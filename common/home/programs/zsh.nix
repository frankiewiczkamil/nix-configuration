{
  enable = true;
  defaultKeymap = "emacs";
  enableCompletion = true;
  autosuggestion.enable = true;
  syntaxHighlighting.enable = true;
  initContent = builtins.readFile ./zshrc;
}
