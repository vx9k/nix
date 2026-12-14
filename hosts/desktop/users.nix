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
      "wheel" # sudo
    ];
    packages = with pkgs; [
      btop-rocm
      fastfetch
      foot
      fuzzel
    ];
  };
}
