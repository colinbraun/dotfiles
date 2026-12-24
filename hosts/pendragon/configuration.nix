{
  config,
  pkgs,
  userSettings,
  ...
}:
{
  system.stateVersion = "24.05";

  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ../common-desktop.nix
    ../../system/custom/wii-u-gc-adapter.nix
    ../../system/steam.nix
    (./. + "../../../system/wm" + ("/" + userSettings.wm) + ".nix")
  ];

  networking.hostName = "pendragon";

  boot = {

    # Bootloader.
    loader.systemd-boot.enable = true;
    loader.efi.canTouchEfiVariables = true;
    # Select additional kernel modules to install (not automatically loaded)
    # Can also select a specific kernel to use if desired
    # extraModulePackages = [
    #   # Virtual camera for OBS
    #   config.boot.kernelPackages.v4l2loopback
    # ];
    # # Modules to be automatically loaded in second stage of boot process
    # kernelModules = [
    #   "v4l2loopback"
    # ];
    extraModprobeConfig = ''
      options v4l2loopback devices=1 video_nr=1 card_label="OBS Cam" exclusive_caps=1
      options mt7921e disable_aspm=1
    '';
    # Kernel
    kernelPackages = pkgs.linuxPackages_latest;
  };

  # Misc things for this machine
  boot.binfmt.emulatedSystems = [ "aarch64-linux" ];

  boot.kernel.sysctl = {
    "net.ipv4.conf.all.forwarding" = true;
  };

  networking.firewall = {
    enable = true;
    allowedTCPPorts = [
      22
      2626
    ];
    allowedUDPPorts = [
      2626
    ];
  };

  services.openssh = {
    enable = true;
    ports = [ 22 ];
    settings = {
      PasswordAuthentication = true;
      AllowUsers = [ "electro" ]; # Allows all users by default. Can be [ "user1" "user2" ]
      UseDns = true;
      X11Forwarding = false;
      PermitRootLogin = "prohibit-password"; # "yes", "without-password", "prohibit-password", "forced-commands-only", "no"
    };
  };

  services.atftpd.enable = true;
  services.atftpd.root = "/tftpboot";

  services.nfs.server.enable = true;
  services.nfs.server.exports = ''
    /srv/nfs/rootfs *(rw,sync,no_subtree_check,no_root_squash)
  '';

  services.udev.extraRules = ''
    # Match the "Lulu" string directly for hidraw permissions
    KERNEL=="hidraw*", ATTRS{product}=="*Keebio*", MODE="0666", TAG+="uaccess", GROUP="users"

    # Standard Vendor/Product match for Boardsource (lulu / Lily58 SMT)
    SUBSYSTEM=="hidraw", ATTRS{idVendor}=="cb10", ATTRS{idProduct}=="1556", MODE="0666", TAG+="uaccess", GROUP="users"
  '';

  environment.systemPackages = with pkgs; [
    # Forces the compiler to link breeze icons/cursors to /run/current-system/sw/share/icons
    kdePackages.breeze
    lutris
  ];
  systemd.services.plasmalogin.environment = {
    XCURSOR_PATH = "/run/current-system/sw/share/icons";
    XCURSOR_THEME = "breeze_cursors";
    XCURSOR_SIZE = "24";
    WLR_NO_HARDWARE_CURSORS = "1"; # Forces the GPU to draw the cursor via software buffer
  };

  services.desktopManager.plasma6.enable = true;
}
