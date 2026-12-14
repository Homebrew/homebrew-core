class Hunk < Formula
  desc "Review-first terminal diff viewer for agent-authored changesets"
  homepage "https://hunk.dev/"
  url "https://github.com/modem-dev/hunk/archive/refs/tags/v0.26.0.tar.gz"
  sha256 "d8348c4ccbf4f71d520decfd7e8e9c4432bb5702c73ea8f8f7e869e654520a99"
  license "MIT"
  head "https://github.com/modem-dev/hunk.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "89db6446d80c4834fa6f5145c5f1ee76b92214379b1309b2e248b14bdbf61380"
    sha256 arm64_golden_gate: "0052db833dbbda928f9f42a663bf4bdd2f76a321a74f97e6ff21e4b5b0f6db10"
    sha256 arm64_tahoe:       "f52902c4679c2382b9bf0d868336bf2761f8afdd4448ff41031ad11641ca369a"
    sha256 arm64_sequoia:     "177bd3f0d9e677c3c175d6dd8bb6216ae415221c4291e8dd6c7d6dfaa54c5874"
    sha256 arm64_linux:       "0e33f5b4f4fce53d76eb6827b0d9ea7a0dee6129a0f5c7be4913dab9eba1096d"
    sha256 x86_64_linux:      "95eb03153f0d38eab894232a8e9eed19e71f85c05fc6d29817c62de76d321fa2"
  end

  depends_on "bun" => :build

  on_linux do
    depends_on "icu4c@79"
  end

  deny_network_access!

  def fetch
    system "bun", "install", "--frozen-lockfile", "--ignore-scripts"
  end

  def install
    system "bun", "run", "build:bin", "--runtime-executable", formula_opt_bin("bun")/"bun"
    libexec.install "dist/hunk", "dist/skills"
    (bin/"hunk").write_env_script libexec/"hunk", HUNK_INSTALL_SOURCE: "homebrew"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/hunk --version")

    help_output = shell_output("#{bin}/hunk --help")
    assert_match("hunk diff", help_output)
    assert_match("hunk skill path", help_output)

    skill_path = shell_output("#{bin}/hunk skill path").strip
    assert_match(/SKILL\.md\z/, skill_path)
    assert_path_exists skill_path, "hunk skill path did not resolve to a bundled skill file: #{skill_path}"
  end
end
