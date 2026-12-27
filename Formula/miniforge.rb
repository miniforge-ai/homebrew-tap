class Miniforge < Formula
  desc "Autonomous software factory — built on MiniForge Core"
  homepage "https://miniforge.ai"
  version "2026.12.27.28"
  license "Apache-2.0"

  on_macos do
    url "https://github.com/miniforge-ai/miniforge/releases/download/v2026.12.27.28/miniforge-macos-arm64"
    sha256 "d6fbfe2cc81b9e647678b120e0dbabe0f6b80f91b47712e95ba46e212e0c35b0"
  end

  on_linux do
    url "https://github.com/miniforge-ai/miniforge/releases/download/v2026.12.27.28/miniforge-linux-x86_64"
    sha256 "9d65062ad1b41508b3b3231173d810729b939c4f1a93838e27d1dd196baa7407"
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
