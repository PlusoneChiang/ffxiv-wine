{ 
  pkgs ? import ./nixpkgs.nix "x86_64-darwin",
  pkgsCross ? pkgs.pkgsCross,
  darwinMinVersion ? "13.5",
  wineSource
}:

let
  wineSourcePath = /. + wineSource;
  wineVersion = builtins.match "Wine version ([0-9][A-Za-z0-9._+-]*)[[:space:]]*"
    (builtins.readFile (wineSourcePath + "/VERSION"));
  mingwGccs = with pkgsCross; [ mingwW64.stdenv.cc ];
  setupHookDarwin = pkgs.makeSetupHook {
    name = "darwin-mingw-hook";
    substitutions = {
      darwinSuffixSalt = pkgs.stdenv.cc.suffixSalt;
      mingwGccsSuffixSalts = map (gcc: gcc.suffixSalt) mingwGccs;
    };
  } ./setup-hook-darwin.sh;
  target_sdk = pkgs.apple-sdk_15;
  darwinMinVersionHook = (pkgs.darwinMinVersionHook darwinMinVersion);
  addDarwinDepsRecursive = drv:
    if pkgs.lib.elem drv [ pkgs.darwinMinVersionHook target_sdk pkgs.stdenv pkgs.bash ] then
      drv
    else
      drv.overrideAttrs (oldAttrs: {
        buildInputs = let
          existingInputs = oldAttrs.buildInputs or [];
          containsAllDeps = pkgs.lib.all (dep: pkgs.lib.elem dep existingInputs) [ target_sdk darwinMinVersionHook ];
          modifiedInputs = if containsAllDeps
            then existingInputs
            else map addDarwinDepsRecursive existingInputs ++ [ target_sdk darwinMinVersionHook ];
        in
          modifiedInputs;
      });
  libiconv = (pkgs.libiconvReal
    .override {
      enableDarwinABICompat = true;
    })
    .overrideAttrs (oldAttrs: {
      buildInputs = [ target_sdk darwinMinVersionHook ];
      configureFlags = oldAttrs.configureFlags ++ [ "--enable-relocatable" ];
      preConfigure = ''
        export CFLAGS="-O3 -march=native -mno-avx"
      '';
    });
  gettext = pkgs.gettext.overrideAttrs (oldAttrs: {
    buildInputs = map addDarwinDepsRecursive (builtins.filter (input: input != pkgs.libiconv) oldAttrs.buildInputs) ++ [ target_sdk darwinMinVersionHook libiconv ];
    configureFlags = oldAttrs.configureFlags ++ [ "--enable-relocatable" ];
    patches = builtins.filter (patch: builtins.match ".*absolute-paths.diff" (toString patch) == null) oldAttrs.patches;
    preConfigure =''export CFLAGS="-O3 -march=native -mno-avx"'';
  });
  gnutls = import ./gnutls.nix {
    inherit pkgs target_sdk darwinMinVersionHook addDarwinDepsRecursive libiconv gettext;
  };
  inherit (import ./sdl.nix { inherit pkgs darwinMinVersionHook; }) sdl3 sdl2Compat;
  gst = pkgs.gst_all_1;
  gstBuildInputs = with gst; [ gstreamer gst-plugins-base gst-plugins-good gst-plugins-bad ]
    ++ [ (import ./gst-libav.nix pkgs) ];
  gstPluginPackages = gstBuildInputs ++ [ gst.gst-plugins-ugly ];
in
pkgs.stdenv.mkDerivation rec {
  pname = "ffxiv-wine";
  version = if wineVersion == null then
    throw "Invalid Wine version in ${wineSource}/VERSION"
  else builtins.head wineVersion;

  src = builtins.path {
    name = "wine-source";
    path = wineSourcePath;
    filter = path: _: builtins.baseNameOf path != ".git";
  };

  strictDeps = true;

  dontAddExtraLibs = true;

  nativeBuildInputs = [
    pkgs.bison
    pkgs.flex
    pkgs.fontforge
    pkgs.pkg-config
    mingwGccs
    setupHookDarwin
  ];

  buildInputs = [
    target_sdk
    darwinMinVersionHook
    pkgs.darwin.moltenvk
    libiconv
    gettext
    sdl2Compat
  ] ++ gstBuildInputs ++
  map addDarwinDepsRecursive
  [
    pkgs.libinotify-kqueue
    pkgs.libpcap
    pkgs.freetype
    gnutls
    pkgs.libpng
  ];

  preConfigure = ''
    export CC="clang"
    export x86_64_CXX="x86_64-w64-mingw32-g++"
    export CFLAGS="-O3 -march=native -mno-avx -Wno-int-conversion"
    export CROSSCFLAGS="-s -O3 -march=native -mno-avx"
    export ac_cv_lib_soname_vulkan=""
    export ac_cv_lib_soname_MoltenVK="libMoltenVK.dylib"
    export ac_cv_lib_soname_SDL2='@loader_path/../../libSDL2-2.0.0.dylib'
    $CC --version
  '';


  NIX_LDFLAGS = toString (map (path: "-rpath " + path) (
      map (x: "${pkgs.lib.getLib x}/lib") (
        pkgs.lib.subtractLists [ target_sdk darwinMinVersionHook sdl2Compat ] buildInputs)
    ));

  dontPatchELF = true;

  enableParallelBuilding = true;

  hardeningDisable = [ "all" ];

  configureFlags = [
    "--disable-option-checking"
    "--enable-win64" # "--enable-archs=x86_64,i386"
    "--disable-tests"
    "--disable-ir50_32"
    "--without-alsa"
    "--without-capi"
    "--without-dbus"
    "--with-inotify"
    "--with-pcap"
    "--without-oss"
    "--without-pulse"
    "--without-udev"
    "--without-v4l2"
    "--without-gsm"
    "--with-mingw"
    "--with-png"
    "--with-sdl"
    "--without-krb5"
    "--with-vulkan"
    "--without-x"
    "--with-gstreamer"
  ];

  buildPhase = ''
    make -j$NIX_BUILD_CORES
  '';

  installPhase = ''
    make install-lib DESTDIR=${placeholder "out"} -j$NIX_BUILD_CORES
    # MoltenVK 由 Wine 動態載入，明確封裝 Nix 選用架構的版本。
    cp ${pkgs.lib.getLib pkgs.darwin.moltenvk}/lib/libMoltenVK.dylib \
      $out${placeholder "out"}/lib/
    # Wine and sdl2-compat load these libraries dynamically.
    cp -L ${sdl2Compat}/lib/libSDL2-2.0.0.dylib ${sdl3}/lib/libSDL3.dylib \
      "$out${placeholder "out"}/lib/"
    mkdir -p "$out${placeholder "out"}/share/licenses"
    cp ${sdl2Compat}/share/licenses/sdl2-compat.txt ${sdl3}/share/licenses/SDL3.txt \
      "$out${placeholder "out"}/share/licenses/"
    cp ${pkgs.lib.getBin pkgs.gst_all_1.gstreamer}/bin/gst-inspect-1.0 \
      $out${placeholder "out"}/bin/
  '';

  passthru.gstreamerPlugins = pkgs.runCommand "winecx-x86_64-gstreamer-plugins" {} ''
    mkdir -p "$out"
    # Select playback plugins only from this build's x86_64 package set.
    for name in coreelements playback asf avi isomp4 matroska libav videoparsersbad \
        deinterlace audioparsers audioconvert audioresample typefindfunctions videoconvertscale videofilter; do
      for root in ${pkgs.lib.escapeShellArgs (map pkgs.lib.getLib gstPluginPackages)}; do
        plugin="$root/lib/gstreamer-1.0/libgst$name.dylib"
        if [ -f "$plugin" ]; then
          ln -s "$plugin" "$out/"
          break
        fi
      done
      test -f "$out/libgst$name.dylib" || { echo "Missing GStreamer plugin: $name" >&2; exit 1; }
    done
  '';

  meta = {
    description = "ffxiv-wine for macOS";
    homepage = "https://www.winehq.org/";
    license = pkgs.lib.licenses.lgpl21Plus;
    platforms = pkgs.lib.platforms.darwin;
  };
}

