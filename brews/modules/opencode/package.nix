{ buildNpmPackage, fetchFromGitHub, lib, nodejs_24 }:

buildNpmPackage {
  pname = "opencode-tools";
  version = "1.0.0-unstable-2026-11-03";

  src = fetchFromGitHub {
    owner = "aamkye";
    repo = "opencode-tools";
    rev = "54ee0d65b1b2392deb4838f3672e778c0559f151";
    hash = "sha256-2MVtZTyeDSTUGu/xY4+vNWeQBp8ykC9A+CPzEl4z6xQ=";
  };

  npmDepsHash = "sha256-eoqzPqxLl8e8q8aIFaKZLaGdw/TiR584VXYoEZO0944=";
  nodejs = nodejs_24;

  # Build the local plugin packages without running upstream's deploy script,
  # which edits the user's OpenCode configuration.
  installPhase = ''
    runHook preInstall
    mkdir -p "$out"
    cp -R dist/opencode-tools-* "$out/"
    runHook postInstall
  '';

  meta = {
    description = "OpenCode V2 terminal plugins and quota server companion";
    homepage = "https://github.com/aamkye/opencode-tools";
    license = lib.licenses.mit;
  };
}
