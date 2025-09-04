{ config, pkgs, ... }: {
  fonts.fontconfig.enable = true;
  #fonts.fontconfig.hinting.style = "full"; # 1
  #fonts.fontconfig.hinting.enable = true;
  fonts.fontconfig.defaultFonts = {
    serif = [ "Noto Serif" ];
    sansSerif = [ "Fira Sans Compressed" ];
    monospace = [
      "MonaspiceAr Nerd Font Mono"
    ]; # the one from konsole or from kate is better?
    emoji = [ "Noto Color Emoji" ];

  };
  home.packages = with pkgs; [
    noto-fonts
    nerd-fonts.monaspace # for konsole, monospace :c
    nerd-fonts.noto # used for emoji ? (look into nheko)
    monaspace # kate, variable size
    fira-sans # nice font
    fira-code-symbols
    unifont_upper
    #(nerdfonts.override { fonts = [  "DroidSansMono" "hasklug"  ]; })
    # wtf Indian
    lohit-fonts.devanagari

  ];
}
