class D2 < Formula
  desc "Modern diagram scripting language that turns text to diagrams"
  homepage "https://d2lang.com/"
  url "https://github.com/d2lang/d2/archive/refs/tags/v0.12.0.tar.gz"
  sha256 "48184898c61e8c9bbbff098e52690893fa871609b2aa46bd5b8961b5b217075b"
  license "MPL-2.0"
  head "https://github.com/d2lang/d2.git", branch: "master"

  bottle do
    manifest_sha256 "0f4db023472d90963e024707e65cdc8210600077d9ebf1306d31cdb1d83e2046"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8b4609fa186752ab90d7b6ae62ff05cf200b266983a651c7a7662b6192fe234e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8b4609fa186752ab90d7b6ae62ff05cf200b266983a651c7a7662b6192fe234e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8b4609fa186752ab90d7b6ae62ff05cf200b266983a651c7a7662b6192fe234e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ea7a47287a881fd8c3897761637c92f24d2ba321e18e4046ff325b9e280d7f84"
    sha256 cellar: :any,                 x86_64_linux:      "5f59550d54abbeeb9530d06b971e0933e741fd49fd39e16bcdbc040910fd2837"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/d2lang/d2/lib/version.Version=v#{version}"
    system "go", "build", *std_go_args(ldflags:)
    man1.install "ci/release/template/man/d2.1"
  end

  test do
    test_file = testpath/"test.d2"
    test_file.write <<~EOS
      homebrew-core -> brew: depends
    EOS

    system bin/"d2", "test.d2"
    assert_path_exists testpath/"test.svg"

    assert_match "dagre is a directed graph layout algorithm implemented natively in Go by Dagro",
      shell_output("#{bin}/d2 layout dagre")

    assert_match version.to_s, shell_output("#{bin}/d2 version")
  end
end
