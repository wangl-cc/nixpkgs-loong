{
  lib,
  fetchFromGitHub,
  rustPlatform,
  versionCheckHook,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rgbctl";
  version = "0.2.0";

  src = fetchFromGitHub {
    owner = "wangl-cc";
    repo = "rgbctl";
    tag = "v${finalAttrs.version}";
    hash = "sha256-VyeC/7Sg0gykpulD5DZ+v79Oel9n7ig4Ue49o4uaAJU=";
  };

  cargoHash = "sha256-i6BDpSzv+68Ad7SbcqA7dLAoymS2MVVH8taLeo7ZUmk=";
  cargoTestFlags = [ "--workspace" ];

  postInstall = ''
    install -Dm644 systemd/rgbctl@.service "$out/lib/systemd/system/rgbctl@.service"
    substituteInPlace "$out/lib/systemd/system/rgbctl@.service" \
      --replace-fail /usr/bin/rgbctl "$out/bin/rgbctl"

    install -Dm644 README.md "$out/share/doc/rgbctl/README.md"
    install -Dm644 -t "$out/share/doc/rgbctl/docs" docs/*.md
    install -Dm644 LICENSE "$out/share/licenses/rgbctl/LICENSE"
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;
  versionCheckProgramArg = "--version";

  meta = {
    description = "Control lighting on supported ENE DDR5 RGB hardware";
    homepage = "https://github.com/wangl-cc/rgbctl";
    license = lib.licenses.gpl2Plus;
    mainProgram = "rgbctl";
    platforms = lib.platforms.linux;
  };
})
