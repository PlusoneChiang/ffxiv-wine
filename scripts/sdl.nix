{ pkgs, darwinMinVersionHook ? null }:

let
  darwinInputs = [ pkgs.apple-sdk_15 ]
    ++ pkgs.lib.optional (darwinMinVersionHook != null) darwinMinVersionHook;
  sdl3 = pkgs.stdenv.mkDerivation (finalAttrs: {
    pname = "SDL3";
    version = "3.4.22";
    src = pkgs.fetchurl {
      url = "https://github.com/libsdl-org/SDL/releases/download/release-${finalAttrs.version}/SDL3-${finalAttrs.version}.tar.gz";
      hash = "sha256-YDEdfreCuk243PKcAcJeBAcZc6Rkox3ZYBbc2+PslCc=";
    };
    nativeBuildInputs = [ pkgs.cmake ];
    buildInputs = darwinInputs;
    cmakeFlags = [ "-DSDL_STATIC=OFF" "-DSDL_TEST_LIBRARY=OFF" ];
    postInstall = ''
      install -Dm644 ../LICENSE.txt "$out/share/licenses/SDL3.txt"
    '';
  });
  sdl2Compat = pkgs.stdenv.mkDerivation (finalAttrs: {
    pname = "sdl2-compat";
    version = "2.32.74";
    src = pkgs.fetchurl {
      url = "https://github.com/libsdl-org/sdl2-compat/releases/download/release-${finalAttrs.version}/sdl2-compat-${finalAttrs.version}.tar.gz";
      hash = "sha256-7Gir3nfi5FnIq8T5WHuJdrXSpleyv9ovs6B5sPiSRYg=";
    };
    nativeBuildInputs = [ pkgs.cmake ];
    buildInputs = darwinInputs ++ [ sdl3 ];
    cmakeFlags = [ "-DSDL2COMPAT_TESTS=OFF" ];
    postInstall = ''
      ln -s sdl2-compat.pc "$out/lib/pkgconfig/sdl2.pc"
      install -Dm644 ../LICENSE.txt "$out/share/licenses/sdl2-compat.txt"
    '';
  });
in {
  inherit sdl3 sdl2Compat;
}
