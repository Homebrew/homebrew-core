class GlabTui < Formula
  desc "Terminal user interface for GitLab and GitHub"
  homepage "https://github.com/rcieri/glab-tui"
  url "https://github.com/rcieri/glab-tui/archive/refs/tags/v0.10.1.tar.gz"
  sha256 "05cbee1c813add5b59425e2d3c927bfc29153f961b43b1739cc7550d11e3f593"
  license "MIT"
  head "https://github.com/rcieri/glab-tui.git", branch: "main"

  bottle do
    manifest_sha256 "e70fbdfd5cbafd82696e6ec6a1f023c3b9348dba89a8759ab3feda50041645b7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3800c598b11a14099081b91dd14eb8d1e208132024df617fe1cd0126b9ab3ea6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "37308d298a328a5963cbe6fccafdb8cece0d90f041ebdfbc7001689491aea7e9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6871219d662675a234a5ab36c9660aca72d598d1e4ca394cb5bc0d6c2152e4a1"
    sha256 cellar: :any,                 arm64_linux:       "ed35de5d7967e4610026cdbb7653518335993344a89f3ff3d8bb3d5099740dce"
    sha256 cellar: :any,                 x86_64_linux:      "5c5c6b9b1d4cb21783115bd00094e9fe0a8659415892fc6a2924165dd343224c"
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
    assert_match "Recent repositories:", shell_output("#{bin}/glab-tui repos")
  end
end
