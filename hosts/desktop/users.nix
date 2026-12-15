{ pkgs, ... }:

{
  users.users.vx = {
    isNormalUser = true;
    extraGroups = [
      "audio"
      "input"
      "render"
      "sev"
      "tss"
      "video"
      "wheel"
      "pi-web"
    ];
    packages = with pkgs; [
      btop-rocm
      fastfetch
      fuzzel
    ];
  };
}
