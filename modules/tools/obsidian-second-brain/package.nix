{ lib, stdenvNoCC, fetchFromGitHub, bash, coreutils, gnused, gnugrep, gawk, perl
, corePath
}:

stdenvNoCC.mkDerivation {
  pname = "obsidian-second-brain-skills";
  version = "0.20.0-unstable-2026-11-14";

  src = fetchFromGitHub {
    owner = "eugeniughelbur";
    repo = "obsidian-second-brain";
    rev = "c3ac9494d8321fa6131147dfe2f59142b8b2c5ad";
    hash = "sha256-Elfpto+rIkLhrc1VUGdRfvi2D/naI1pSgc99Z7S3j/4=";
  };

  nativeBuildInputs = [ bash coreutils gnused gnugrep gawk perl ];
  buildPhase = ''
    runHook preBuild
    bash scripts/build.sh --platform agent-skills
    # Global installs must work from any workspace, not just the vault root.
    while IFS= read -r -d "" skill; do
      substituteInPlace "$skill" \
        --replace-quiet '.agents/skills/obsidian-core' ${lib.escapeShellArg corePath}
    done < <(find dist/agent-skills/skills -name SKILL.md -print0)
    # The upstream adapter omits the lock file; retain it for uv's resolver.
    cp uv.lock dist/agent-skills/skills/obsidian-core/uv.lock
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out"
    cp -R dist/agent-skills/skills "$out/skills"
    runHook postInstall
  '';

  meta = {
    description = "Obsidian second brain command skills and shared Python toolkit";
    homepage = "https://github.com/eugeniughelbur/obsidian-second-brain";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
  };
}
