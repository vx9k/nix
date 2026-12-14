{
  hardware = {
    enableAllFirmware = true;
    enableAllHardware = true;

    cpu = {
      amd.sev.enable = true;
      x86.msr.enable = true;
    };

    graphics = {
      enable = true;
      enable32Bit = true;
    };

    amdgpu = {
      initrd.enable = true;
      opencl.enable = true;
    };
  };
}
