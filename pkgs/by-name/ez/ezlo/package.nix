{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  sqlite,
  nix-update-script,
  zsh,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "ezlo";
  version = "0.2.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "denisidoro";
    repo = "ezlo";
    tag = "v${finalAttrs.version}";
    hash = "sha256-rqYo265wxKD+dn4w2iHJ0CzMtU3cxmkDoCZjKmG6sQI=";
  };

  patches = [
    # Use sandbox-independent path fixtures and wait for the PTY dropdown to redraw.
    ./fix-tests.patch
  ];

  postPatch = ''
    # The PTY harness clears its environment; give it the build PATH explicitly.
    substituteInPlace tests/zsh_pty_test.rs \
      --replace-fail '"/usr/bin:/bin:/usr/local/bin"' 'std::env::var_os("PATH").expect("PATH")' \
      --replace-fail '"/bin/sh"' '"${dirOf stdenv.shell}/sh"'
  '';

  cargoHash = "sha256-tGwjBAIGbt1QoQyWLpZApmFX82IXX6qK7xFMAQWAtVM=";

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    sqlite
  ];

  nativeCheckInputs = [ zsh ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "A talking hat for your terminal: live completion, pre-flight checks and fill-in-the-blanks recipes";
    homepage = "https://github.com/denisidoro/ezlo";
    changelog = "https://github.com/denisidoro/ezlo/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ ];
    mainProgram = "ezlo";
  };
})
