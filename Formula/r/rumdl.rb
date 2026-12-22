class Rumdl < Formula
  desc "Markdown Linter and Formatter written in Rust"
  homepage "https://github.com/rvben/rumdl"
  url "https://github.com/rvben/rumdl/archive/refs/tags/v0.4.3.tar.gz"
  sha256 "2a250df4e1656004b0111b4b2dea9731f625e8df41b4e20a65366ab13a0cade8"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "886dc30e8c4f55f0021bc7c0a41abdd5a54e2701e500056f3448fc54cb0bf2c4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "296a27866778f41cfae40c32f7e560e081d48088f4e6ad8b134dc4a4c02cb647"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b28444ecbcae5ed43da7baf80f78e832b1bc910de414b532651be890e82c385d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6f41ecdcf4f8cad4918c9c419a92bd8726ab9e615d9a2bdb1b53fc339953e849"
    sha256 cellar: :any,                 arm64_linux:       "c7262dba3560b62eb386cd473359237c2160825cac91347532e0c91eaed9da40"
    sha256 cellar: :any,                 x86_64_linux:      "2a408b6646274d36caef06a56a8dcce915988b66f9ffdd4d611a0d490246df89"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"rumdl", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rumdl version")

    (testpath/"test-bad.md").write <<~MARKDOWN
      # Header 1
      body
    MARKDOWN
    (testpath/"test-good.md").write <<~MARKDOWN
      # Header 1

      body
    MARKDOWN

    assert_match "Success", shell_output("#{bin}/rumdl check test-good.md")
    assert_match "MD022", shell_output("#{bin}/rumdl check test-bad.md 2>&1", 1)
    assert_match "Fixed", shell_output("#{bin}/rumdl fmt test-bad.md")
    assert_equal (testpath/"test-good.md").read, (testpath/"test-bad.md").read
  end
end
