class Mado < Formula
  desc "Fast Markdown linter written in Rust"
  homepage "https://github.com/akiomik/mado"
  url "https://github.com/akiomik/mado/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "2f660041caaa0e91365a4c5332b14ffb64f1930b5395a611cbb1cdf6f3991829"
  license "Apache-2.0"
  head "https://github.com/akiomik/mado.git", branch: "main"

  bottle do
    manifest_sha256 "c20bc1b9da4c95f3d1794612beca131a8f03f10b051b1a5c31844867cd197655"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "73a2d75bb1d49eac9143d61194a42ea90e5fce7ec072fbe7ac6a873911285407"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e17a5fda94820f3c0618f8dccfc793d09c49c41069b50adfe96e30e9fcf0a718"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5a771b4c25ee31069620cdedd65cb3a84a27eb9488dce0d9c334b8d61842ffa8"
    sha256 cellar: :any,                 arm64_linux:       "dc39d03901366d85ceffe4232896448a1c7ead303500c33a49363b2c7fc1e5ec"
    sha256 cellar: :any,                 x86_64_linux:      "45580ff80e2bc2d2046633a65222bf4f40f0abdf44e45132a9c075ab9d6b7487"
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
    assert_match version.to_s, shell_output("#{bin}/mado --version")

    (testpath/"bad.md").write <<~MARKDOWN
      # Heading 1
      body without blank line
    MARKDOWN
    refute_empty shell_output("#{bin}/mado check #{testpath}/bad.md 2>&1", 1)

    (testpath/"good.md").write <<~MARKDOWN
      # Heading 1

      body with blank line
    MARKDOWN
    assert_match "All checks passed!", shell_output("#{bin}/mado check #{testpath}/good.md")
  end
end
