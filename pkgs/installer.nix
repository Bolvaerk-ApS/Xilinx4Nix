{
  requireFile,
  stdenv,
  writeTextFile,
  buildFHSEnv,
  expect,
  ncurses5,
  ncurses6,
}: let
  fhs = buildFHSEnv {
    name = "install-env";
    targetPkgs = pkgs:
      with pkgs; [
        lsb-release
      ];

    extraBwrapArgs = [
      "--bind $out/opt /opt"
    ];
  };
  configFile = writeTextFile {
    name = "install-config.txt";
    text = import ./config.nix {};
  };
  vivado = stdenv.mkDerivation {
    name = "vivado";
    version = "2025.2";
    src = requireFile {
      name = "FPGAs_AdaptiveSoCs_Unified_SDI_2025.1_0530_0145_Lin64.bin";
      url = "https://www.xilinx.com/support/download.html";
      hash = "sha256-vKpzOJPkXjO2aQjZil5S1+T+QIwuCaJUgqmrb7qiN2M=";
    };

    nativeBuildInputs = [fhs];

    phases = ["installPhase"];

    installPhase = ''
      mkdir -p $out/opt/

      ${expect}/bin/expect -c '
      spawn ${fhs}/bin/install-env $env(src) -- -b AuthTokenGen
      expect "E-mail Address:"
      send "s245236@dtu.dk\r"
      expect "Password:"
      send {ud%%A2k%H&CFFT$j&r#agdU%}
      send "\r"
      expect eof
      '

      ${fhs}/bin/install-env $src -- -a XilinxEULA,3rdPartyEULA -b Install -c ${configFile}
    '';

    outputHashAlgo = "sha1";
    outputHashMode = "recursive";
    outputHash = "sha1-JuV79G4cBA7sNG0nA3AL2ATAr+g=";
  };
in
  buildFHSEnv {
    name = "vivadoo";
    targetPkgs = pkgs: let
      ncurses5' = ncurses5.overrideAttrs (old: {
        configureFlags = old.configureFlags ++ ["--with-termlib"];
        postFixup = "";
      });

      ncurses6' = ncurses6.overrideAttrs (old: {
        configureFlags = old.configureFlags ++ ["--with-termlib"];
        postFixup = "";
      });
    in
      with pkgs; [
        vivado
        ncurses5'
        (ncurses5'.override {unicodeSupport = false;})
        ncurses6'
        (ncurses6'.override {unicodeSupport = false;})
        stdenv.cc.cc
        stdenv.cc.cc.lib
        zlib
        glibc
        glibc.dev
        glibc.static
        gcc

        fontconfig
        freetype
        xorg.libX11
        xorg.libXext
        xorg.libXrender
        xorg.libXtst
        xorg.libXi
        libxcrypt-legacy

        graphviz
        nettools
        unzip

        ocl-icd
        opencl-headers
        opencl-clhpp

        libyaml
        libidn
        binutils
        lsb-release

        graphviz
        (lib.hiPrio gcc)
        unzip
        nettools
      ];

    extraBwrapArgs = [
      "--ro-bind ${vivado}/opt /opt"
    ];

    runScript = "/opt/2025.1/Vivado/bin/vivado";
  }
