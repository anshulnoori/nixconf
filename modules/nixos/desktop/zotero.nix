_: {
  flake.modules.nixos.desktop.services.flatpak.packages = [
    {
      appId = "org.zotero.Zotero";
      origin = "flathub";
    }
  ];
}
