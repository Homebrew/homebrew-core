class Mddog < Formula
  desc "GitHub-style terminal Markdown viewer with big headings, diagrams, and math"
  homepage "https://github.com/qu8n/mddog"
  url "https://github.com/qu8n/mddog/archive/refs/tags/v2.1.0.tar.gz"
  sha256 "1f5eba3d6bd12ab0132950ea097fa557f1b135d6bcb5f1c6365188f99c7a41d8"
  license "MIT"
  head "https://github.com/qu8n/mddog.git", branch: "main"

  bottle do
    manifest_sha256 "e4051265187414f7787b84dbd602ea7247385714291a521da7cecf6e8f77fc7b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4824f1678538390fbcdd018127d6e7adfdaf1ac6b4f5d7b718501463e9b0362d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2623c5a649c3f7c3cefb8840f8ca7f90d7d567f40bb3062316ec229718b86491"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cb93dd970a3ba555f74d4fa6fb98caef33fff805134181169bd5dcbb5506ab38"
    sha256 cellar: :any,                 arm64_linux:       "e09ce147ba3addc65066c2e323487a476edc6e4e2bb38c05611270bc8bd17c36"
    sha256 cellar: :any,                 x86_64_linux:      "670e80240712fbed5a929dee63663eec4065887399e2dc09b9517fa017b219d5"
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
