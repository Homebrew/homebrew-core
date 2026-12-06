class Paneru < Formula
  desc "Sliding, tiling window manager for MacOS"
  homepage "https://github.com/karinushka/paneru"
  url "https://github.com/karinushka/paneru/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "89a23cb54e425f4d47b1a618d1d1f5671be932724b003fcdf3ccab9b01c6bbff"
  license "MIT"
  head "https://github.com/karinushka/paneru.git", branch: "main"

  bottle do
    manifest_sha256 "685dc362ab3fac15e6a91fefe7fd9078e30f95f93d9ec3088441d18c5b25c061"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "229768c0b2a9af624539cf33f9bcaffa36707a4de966e67190721102af45547e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "377e57af75601f29a997f927e1a069f203eb05489b0574c820ba9403d26eba5f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e8fced2d1cb2d862b2334ed5cd962329d9aa68a54063b8a63c549d15807c6d1d"
  end

  depends_on "rust" => :build
  depends_on :macos

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  # The test verifies that the binary has been correctly installed.
  # Once the binary is installed, the user will have to:
  # - Configure the initial configuration file.
  # - Start the binary directly or install it as a service.
  # - Grant the required AXUI priviledge in System Preferences.
  test do
    assert_match version.to_s, shell_output("#{bin}/paneru --version")
  end
end
