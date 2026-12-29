class Miniforge < Formula
  desc "Autonomous software factory — built on MiniForge Core"
  homepage "https://miniforge.ai"
  version "2026.12.29.32"
  license "Apache-2.0"

  on_macos do
    url "https://github.com/miniforge-ai/miniforge/releases/download/v2026.12.29.32/miniforge-macos-arm64"
    sha256 "f135969cc03ab5c6d18d0a9a61f389aff682c538c1ebd21e7256861ce7c4a15b"
  end

  on_linux do
    url "https://github.com/miniforge-ai/miniforge/releases/download/v2026.12.29.32/miniforge-linux-x86_64"
    sha256 "7ff05286fe69a3ecb9fa544a55fbce3e0b25fecaf73050bea974df85f008aa86"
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
