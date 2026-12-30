class Hunk < Formula
  desc "Review-first terminal diff viewer for agent-authored changesets"
  homepage "https://hunk.dev/"
  url "https://github.com/modem-dev/hunk/archive/refs/tags/v0.27.0.tar.gz"
  sha256 "176ac726d22637d17d037738bcf73d53ed2091d416448f4581e50f179a8e55eb"
  license "MIT"
  head "https://github.com/modem-dev/hunk.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "0ac42d3c5e9cd241adc68c74f344dc0c9ffecd0d4ae2065d2e0d1e67a9af64f6"
    sha256 arm64_golden_gate: "a7cefb1189b6f26e2a24b1a180b0e2b6d5c7b5baf1a7e366b03c1355ebd94e4e"
    sha256 arm64_tahoe:       "d76c32dec29599cfaee2cb7dce9542fa8c38a7d135eb19fca9f50395ae4249aa"
    sha256 arm64_sequoia:     "3dfe5284cf6191c0d7e2e6389dfa76f2e3d6725a842875407df95a9149bc83c6"
    sha256 arm64_linux:       "1f8671b1cb777b865c38fdd7cec89f847951f9848f3377bb9193f3dfdf560fcc"
    sha256 x86_64_linux:      "9bf4ce079d8fbec42b176435297076cd0296bc3dfefa573c692d7910c5f4597c"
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
