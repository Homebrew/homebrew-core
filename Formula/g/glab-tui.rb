class GlabTui < Formula
  desc "Terminal user interface for GitLab and GitHub"
  homepage "https://github.com/rcieri/glab-tui"
  url "https://github.com/rcieri/glab-tui/archive/refs/tags/v0.10.0.tar.gz"
  sha256 "f4b8825f78920a676004fbd91680a9d8985cba121c25cd9063ecea372234bcdf"
  license "MIT"
  head "https://github.com/rcieri/glab-tui.git", branch: "main"

  bottle do
    manifest_sha256 "6cf3e32572846040f314827e6087e173333a7f6c6318790064794d2f68383e08"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b96cd7fb3fff11e0b4a8ac8248df787aabd39d58cfb5b872cd991055e5a57a0e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a2ce5868f0022868ef3b6cbcd6f9ff11c06bef6662b0c5a0c91492dde7b920e0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9d20c3c14b45af2d493af18c4c2528567c9b6d90cda7fcf6386145f3b2c7dcbd"
    sha256 cellar: :any,                 arm64_linux:       "0d300df2ad70b2b7a4056e643f6d6bff0f824c9ca0e4963acf1e4fb1dd7b6c5d"
    sha256 cellar: :any,                 x86_64_linux:      "b90839e234afb4953ca547c306c35cb416c6afb99a76cbd9376295545e64f00a"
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
