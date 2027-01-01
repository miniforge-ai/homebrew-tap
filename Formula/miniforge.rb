class Miniforge < Formula
  desc "Autonomous software factory — built on MiniForge Core"
  homepage "https://miniforge.ai"
  version "2027.01.01.18"
  license "Apache-2.0"

  on_macos do
    url "https://github.com/miniforge-ai/miniforge/releases/download/v2027.01.01.18/miniforge-macos-arm64"
    sha256 "9bdd43f85d253e7942365e6e34f68dd98ce13e7c99c1d8c8627b2865d087040c"
  end

  on_linux do
    url "https://github.com/miniforge-ai/miniforge/releases/download/v2027.01.01.18/miniforge-linux-x86_64"
    sha256 "7bf659536fd08a9022c6a12113d464e3d526637e65e5be0353b442cc09ffdcab"
  end

  depends_on "babashka"

  def install
    jar_name = "miniforge.jar"
    if OS.mac?
      libexec.install "miniforge-macos-arm64" => jar_name
    else
      libexec.install "miniforge-linux-x86_64" => jar_name
    end

    (bin/"mf").write <<~SH
      #!/bin/bash
      min="1.13.229"
      have="$(bb --version 2>/dev/null | sed 's/^babashka v//')"
      if [ "$(printf '%s\\n' "$min" "$have" | sort -V | head -n1)" != "$min" ]; then
        echo "mf: needs babashka >= $min (found: ${have:-none}); run: brew upgrade babashka" >&2
        exit 1
      fi
      exec bb --jar "#{libexec}/#{jar_name}" -m ai.miniforge.cli.main "$@"
    SH
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mf version")
  end
end
