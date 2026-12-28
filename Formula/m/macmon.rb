class Macmon < Formula
  desc "Sudoless performance monitoring for Apple Silicon processors"
  homepage "https://github.com/vladkens/macmon"
  url "https://github.com/vladkens/macmon/archive/refs/tags/v0.13.0.tar.gz"
  sha256 "662b9e6f5af261bf0551451452f323c26ce2465b78c6fca8cdf8a88fcc947166"
  license "MIT"
  head "https://github.com/vladkens/macmon.git", branch: "main"

  bottle do
    manifest_sha256 "ae140ec7d93365a1aac0e78e5e90c6a260c67971fdfc8ee796c9e3e7351f070b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "170195aa9ee2a453ef1087ba5fa551477955085577eb2146819e4fb288beb59d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "605216f68873904738918d29bc0400e3d51150c68fbc4608a0252e884e4df505"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "96dc300e47f07558b93b62a0015c8f1a4cc4387320635076a3e52888f663e4fb"
  end

  depends_on "rust" => :build
  depends_on arch: :arm64
  depends_on :macos

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/macmon --version")
    assert_match "hw.nperflevels", shell_output("#{bin}/macmon debug 2>&1")
  end
end
