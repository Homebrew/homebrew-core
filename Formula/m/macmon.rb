class Macmon < Formula
  desc "Sudoless performance monitoring for Apple Silicon processors"
  homepage "https://github.com/vladkens/macmon"
  url "https://github.com/vladkens/macmon/archive/refs/tags/v0.12.3.tar.gz"
  sha256 "f0603dbd50be820b4faad2bd7d91825420160887920273fed19e43c777bfb1b3"
  license "MIT"
  head "https://github.com/vladkens/macmon.git", branch: "main"

  bottle do
    manifest_sha256 "6e51120746e203d603bc0824a1818c7faccb93838f8ff0b1cb4cd3b0661c39e8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d6f4be308c643adafda19adb4d48dcb85ad604509a42ee1d77f324965f53aa59"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "be1ea008af766763c3d1d22662738eacda3e27f9c52cc34694cc5f084d449014"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4e0916bed7a7aded33444b158df2e8ab19ac919aecd3cad51c831e038859f8e2"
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
