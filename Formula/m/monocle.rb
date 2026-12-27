class Monocle < Formula
  desc "See through all BGP data with a monocle"
  homepage "https://github.com/bgpkit/monocle"
  url "https://github.com/bgpkit/monocle/archive/refs/tags/v1.6.4.tar.gz"
  sha256 "a6780aa230ffb97b9ec5500694d0adf7e7d16306d235a86bdc1b51e44027d3c0"
  license "MIT"

  bottle do
    manifest_sha256 "634277e7de320c356f841cf406a21cd60c3743ff2a7a2a93bed7f251e3d24544"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "eb25255cdb31dfc23c0be82e78f6fb15b31f173e5ac4e7f3c388e35a2792cf64"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a2e482b8f6a57c2e4bad2a6c434c20f8593d88f023a0549463d31b0aad3af8c3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bb2479d8ab8d257b4fd09a2674f5352f1680917300c4917050eb3058f3ca84d5"
    sha256 cellar: :any,                 arm64_linux:       "afaa1c7f6b1acbafee1bd8f26050bd72caf63c4b4609d786e9195377f4a1cdc6"
    sha256 cellar: :any,                 x86_64_linux:      "3610d0334ec50c994763cb0aeeca0f7a0af1dd89e112d369d4968b39fa4c9f61"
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
    output = shell_output("#{bin}/monocle time 1735322400 --simple")
    assert_match "2024-12-27T18:00:00+00:00", output
  end
end
