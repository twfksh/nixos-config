{ ... }: {

  flake.modules.nixos.fonts = { pkgs, ... }: {
    # UI font: Ubuntu Sans. Noctalia shell: Inter. Monospace prefers OpenMono
    # (plain, for editors) and OpenMono Nerd (for terminals, one cell per icon),
    # with JetBrains Mono, Maple Mono NF and Symbols Nerd Font Mono also
    # available (the latter supplies icon glyphs the plain fonts lack).
    #
    # Noto covers Bengali (Noto Sans/Serif Bengali) and the other non-CJK
    # scripts. CJK and emoji are separate packages. Unifont is the last-resort
    # fallback for anything Noto misses.
    fonts.packages = with pkgs; [
      # UI / shell / monospace
      ubuntu-sans
      inter
      (callPackage ../../../pkgs/openmono { })
      jetbrains-mono
      nerd-fonts.jetbrains-mono
      nerd-fonts.ubuntu
      maple-mono.NF
      nerd-fonts.symbols-only

      # Programming and icon fonts
      dejavu_fonts
      font-awesome
      hackgen-nf-font
      ibm-plex
      material-icons
      minecraftia
      nerd-fonts.im-writing
      nerd-fonts.blex-mono
      nerd-fonts.iosevka-term
      nerd-fonts.lilex
      nerd-fonts.fira-mono
      nerd-fonts.fira-code
      roboto
      roboto-mono
      symbola
      terminus_font

      # Script, CJK, emoji, and fallback coverage
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      noto-fonts-color-emoji
      noto-fonts-monochrome-emoji
      unifont
    ];

    fonts.fontconfig = {
      defaultFonts = {
        sansSerif = [
          "Ubuntu Sans"
          "Noto Sans"
          "Noto Sans Bengali"
        ];
        serif = [
          "Noto Serif"
          "Noto Serif Bengali"
        ];
        monospace = [
          "OpenMono"
          "OpenMono Nerd"
          "JetBrainsMono Nerd Font"
          "JetBrains Mono"
          "Noto Sans Mono"
          "Noto Sans Bengali"
        ];
        emoji = [ "Noto Color Emoji" ];
      };

      # This file is applied after the generic aliases above. The appended
      # families are only used for glyphs the requested font is missing.
      # localConf is written verbatim as local.conf, so it needs the fontconfig
      # root element; without it fontconfig rejects the whole file.
      localConf = ''
        <fontconfig>
        <!-- OpenMono is plain for editors; append Nerd icons and Bengali.
             OpenMono Nerd already carries its icons, so it only needs Bengali. -->
        <match target="pattern">
          <test qual="any" name="family"><string>OpenMono</string></test>
          <edit name="family" mode="append" binding="strong">
            <string>Symbols Nerd Font Mono</string>
          </edit>
        </match>
        <match target="pattern">
          <test qual="any" name="family"><string>OpenMono</string></test>
          <edit name="family" mode="append" binding="strong">
            <string>Noto Sans Bengali</string>
          </edit>
        </match>
        <match target="pattern">
          <test qual="any" name="family"><string>OpenMono Nerd</string></test>
          <edit name="family" mode="append" binding="strong">
            <string>Noto Sans Bengali</string>
          </edit>
        </match>

        <!-- Nerd Font icons for JetBrains Mono. -->
        <match target="pattern">
          <test qual="any" name="family"><string>JetBrains Mono</string></test>
          <edit name="family" mode="append" binding="strong">
            <string>Symbols Nerd Font Mono</string>
          </edit>
        </match>

        <!-- Bengali: try Noto before FreeSans/Unifont, which have Bengali
             glyphs but do not shape conjuncts and matras correctly. -->
        <match target="pattern">
          <test qual="any" name="family"><string>Ubuntu Sans</string></test>
          <edit name="family" mode="append" binding="strong">
            <string>Noto Sans Bengali</string>
          </edit>
        </match>
        <match target="pattern">
          <test qual="any" name="family"><string>JetBrains Mono</string></test>
          <edit name="family" mode="append" binding="strong">
            <string>Noto Sans Bengali</string>
          </edit>
        </match>
        <match target="pattern">
          <test qual="any" name="family"><string>JetBrainsMono Nerd Font</string></test>
          <edit name="family" mode="append" binding="strong">
            <string>Noto Sans Bengali</string>
          </edit>
        </match>
        </fontconfig>
      '';
    };
  };

}
