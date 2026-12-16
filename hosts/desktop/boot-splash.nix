# Plymouth with the built-in text-mode "tribar" theme, to match ly's TUI.
# It runs in the systemd stage 1, so the bcachefs passphrase prompt for / is
# drawn by plymouth (the "quiet splash" kernel parameters are in ./kernel.nix).
{
  boot.plymouth = {
    enable = true;
    theme = "tribar";
  };
}
