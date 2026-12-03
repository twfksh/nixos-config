{ ... }: {

  flake.modules.nixos.locale = { ... }: {
    time.timeZone = "Asia/Dhaka";
    i18n.defaultLocale = "en_US.UTF-8";
  };

}
