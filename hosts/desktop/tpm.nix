{ pkgs, ... }:

let
  tcti = "device:/dev/tpmrm0";

  opensslConf = pkgs.writeText "openssl.cnf" ''
    .include ${pkgs.openssl.out}/etc/ssl/openssl.cnf

    [provider_sect]
    tpm2 = tpm2_sect

    [tpm2_sect]
    module = ${pkgs.tpm2-openssl}/lib/ossl-modules/tpm2.so
  '';
in
{
  boot.initrd.systemd.tpm2.enable = true;

  security.tpm2 = {
    enable = true;
    applyUdevRules = true;
    pkcs11.enable = true;
    tctiEnvironment = {
      enable = true;
      interface = "device";
      deviceConf = "/dev/tpmrm0";
    };
  };

  environment = {
    systemPackages = with pkgs; [
      openssl
      tpm2-openssl
      tpm2-tools
    ];

    variables = {
      OPENSSL_CONF = "${opensslConf}";
      TPM2OPENSSL_TCTI = tcti;
    };
  };
}
