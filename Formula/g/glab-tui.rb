class GlabTui < Formula
  desc "Terminal user interface for GitLab and GitHub"
  homepage "https://github.com/rcieri/glab-tui"
  url "https://github.com/rcieri/glab-tui/archive/refs/tags/v0.10.0.tar.gz"
  sha256 "f4b8825f78920a676004fbd91680a9d8985cba121c25cd9063ecea372234bcdf"
  license "MIT"
  head "https://github.com/rcieri/glab-tui.git", branch: "main"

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
