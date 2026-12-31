class D2 < Formula
  desc "Modern diagram scripting language that turns text to diagrams"
  homepage "https://d2lang.com/"
  url "https://github.com/d2lang/d2/archive/refs/tags/v0.12.2.tar.gz"
  sha256 "fe53ade74d734b121811e3916209dfd77d9bf9091ca0ede9d7098692ccdd25be"
  license "MPL-2.0"
  head "https://github.com/d2lang/d2.git", branch: "master"

  bottle do
    manifest_sha256 "f71f56b0376a4bd8815c96d1cac75f14ff9dfd19b434780a6f6d067c523c8e28"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "28006a38632d6bf4ef0a6791526a30cf6889bc0c40ecbc3b32d2fc101ea0d080"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "28006a38632d6bf4ef0a6791526a30cf6889bc0c40ecbc3b32d2fc101ea0d080"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "28006a38632d6bf4ef0a6791526a30cf6889bc0c40ecbc3b32d2fc101ea0d080"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "36c0b2c5bb8c1c69713c03dc8ee4ff261a3fdd78fe40d916ca8e95914d33838a"
    sha256 cellar: :any,                 x86_64_linux:      "585be3c44383139ccea8f1dd0065f84e3078c1bf040f07e04b13dad45c0df5b8"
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
