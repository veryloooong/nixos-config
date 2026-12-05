{ pkgs, ... }:

let
  mkFont =
    {
      pname,
      version,
      src,
      unpack,
      files,
      format,
    }:
    pkgs.stdenvNoCC.mkDerivation {
      inherit pname version src;

      unpackPhase = ''
        runHook preUnpack
        ${unpack} "$src"
        runHook postUnpack
      '';

      installPhase = ''
        runHook preInstall
        install -Dm644 ${files} -t "$out/share/fonts/${format}"
        runHook postInstall
      '';
    };

  unzip = "${pkgs.unzip}/bin/unzip";
  unpack7z = "${pkgs.p7zip}/bin/7z x";
in
{
  fonts.enableDefaultPackages = true;
  fonts.packages = [
    pkgs.cascadia-code
    pkgs.inter
    pkgs.noto-fonts
    pkgs.noto-fonts-color-emoji
    pkgs.noto-fonts-cjk-sans
    pkgs.corefonts
    (mkFont {
      pname = "microsoft-aptos";
      version = "4.4.0";
      src = ../assets/Microsoft-Aptos-Fonts.zip;
      unpack = unzip;
      files = "*.ttf";
      format = "truetype";
    })
    (mkFont {
      pname = "mi-sans";
      version = "1.0.0";
      src = ../assets/MiSans.7z;
      unpack = unpack7z;
      files = "*.otf";
      format = "opentype";
    })
    (mkFont {
      pname = "sf-pro";
      version = "1.0.0";
      src = ../assets/sf-pro.7z;
      unpack = unpack7z;
      files = "*.otf";
      format = "opentype";
    })
    (mkFont {
      pname = "obel-mono";
      version = "1.004";
      src = ../assets/ObelMono-1.004.zip;
      unpack = unzip;
      files = "ObelMono-1.004/ObelMono/ttf/variable/*.ttf";
      format = "truetype";
    })
  ];
}
