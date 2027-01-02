class JumpRs < Formula
  desc "Jump to a directory using a mnemonic tag"
  homepage "https://github.com/WowYouCanReallyDance/jump-rs"
  url "https://github.com/WowYouCanReallyDance/jump-rs/archive/refs/tags/v0.1.7.tar.gz"
  sha256 "c75dda2b4a4bca04741eb74b0974bd431f3084ac32fbd35fc70f76a8b18173ad"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/WowYouCanReallyDance/jump-rs.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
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
    assert_match version.to_s, shell_output("#{bin}/jump-rs --version")
  end
end
