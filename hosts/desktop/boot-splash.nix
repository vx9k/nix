# Plymouth with the "bgrt" theme: the firmware's boot logo (from the ACPI
# BGRT table) stays on screen with a spinner under it, so the splash carries
# on from the UEFI logo without a flash. It runs in the systemd stage 1, so
# the bcachefs passphrase prompt for / is drawn by plymouth (the "quiet
# splash" kernel parameters are in ./kernel.nix).
{
  boot.plymouth = {
    enable = true;
    theme = "bgrt";
  };
}
