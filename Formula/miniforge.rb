class Miniforge < Formula
  desc "Autonomous software factory — built on MiniForge Core"
  homepage "https://miniforge.ai"
  version "2026.12.25.49"
  license "Apache-2.0"

  on_macos do
    url "https://github.com/miniforge-ai/miniforge/releases/download/v2026.12.25.49/miniforge-macos-arm64"
    sha256 "dbe6a4abea31270573c5ff0879cdb3024a1594f92743781654a22f7cd00cbcb9"
  end

  on_linux do
    url "https://github.com/miniforge-ai/miniforge/releases/download/v2026.12.25.49/miniforge-linux-x86_64"
    sha256 "b5cf136f2e7bef326e9d831f9beb98605d0a5e80cb33998b9f5df2ed4138aa79"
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
      min="1.12.215"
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
