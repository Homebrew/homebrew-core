class TryRs < Formula
  desc "Temporary workspace manager for fast experimentation in the terminal"
  homepage "https://try-rs.org/"
  url "https://github.com/tassiovirginio/try-rs/archive/refs/tags/v1.7.18.tar.gz"
  sha256 "9dabb31f8119927816c5b3953930dc350729e2797d33348d70d52611f752874f"
  license "MIT"
  head "https://github.com/tassiovirginio/try-rs.git", branch: "main"

  bottle do
    manifest_sha256 "7fa0c03bb095cb5003f68d2e36c72ba286fb536f6b0905f978182a1af68a79e1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ae67080ff80ea565e40eb2d0551693e38991213af02ba07dfbea88fc3385a0b4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "361e0fcc04ba485391aa933aab8c886b1c9eaacc8c6bd9a80dae04a763fe3dad"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d3f2d00203f8d716bd622bb8e8742af352870297506b79fe3b0593b295dd94d8"
    sha256 cellar: :any,                 arm64_linux:       "2cb3da5c73a1fdf98285af607caf345152a381519baf8508e1c597765f5cae23"
    sha256 cellar: :any,                 x86_64_linux:      "1db1868c1fa797f19bf452fe5180fe388ff6254c35a3eac29d431e3f6f6e9f1c"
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
    assert_match version.to_s, shell_output("#{bin}/try-rs --version")
    assert_match "command try-rs", shell_output("#{bin}/try-rs --setup-stdout zsh")
  end
end
