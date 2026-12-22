class Mddog < Formula
  desc "GitHub-style terminal Markdown viewer with big headings, diagrams, and math"
  homepage "https://github.com/qu8n/mddog"
  url "https://github.com/qu8n/mddog/archive/refs/tags/v2.0.1.tar.gz"
  sha256 "c37d30e76fa588823f4a1c6a4ae388e3c54b1b3b78b5aaffb3cfd177b29d2ac0"
  license "MIT"
  head "https://github.com/qu8n/mddog.git", branch: "main"

  bottle do
    manifest_sha256 "536b95a6365927f446302129c6cb1c546a615d1bd55437951ea3d6a485a46b68"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bbad828b75410f0656f4ef0d1a6bb7d6827e06e2159700e633b75acf3ad4c8ca"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0cc60777e12f32a031cfe64ab1c6cbc5b28f2f0add02cb18e8cac8cfccbc174d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ec3d14541413ee0911082b5a5c759a7aa49c742600f1e970b6dd7ec135ffbf63"
    sha256 cellar: :any,                 arm64_linux:       "a398f4c5d7b8f65126dcd8936b0bc4e8050c9132dc2e8aff6b7097c7a1d65663"
    sha256 cellar: :any,                 x86_64_linux:      "495c369b4e49b789bd11f23195934d00b07ce89d4fbbe89aeda76c3fb13c5fc6"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mdd --version")

    (testpath/"test.md").write <<~MARKDOWN
      # Hello

      Some *text* and `code`.

      | a | b |
      |---|---|
      | 1 | 2 |
    MARKDOWN

    system bin/"mdd", "--render", testpath/"out.png", "--cols", "40", "--rows", "10",
                      "--theme", "light", testpath/"test.md"
    assert_equal "\x89PNG".b, File.binread(testpath/"out.png", 4)
  end
end
