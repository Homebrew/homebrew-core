class RioTerminal < Formula
  desc "Hardware-accelerated GPU terminal emulator powered by WebGPU"
  homepage "https://rioterm.com/"
  url "https://github.com/raphamorim/rio/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "becb1a4a7df789f6786d61034214569f0bb575f4bb04b99090213751f71f0693"
  license "MIT"
  head "https://github.com/raphamorim/rio.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "056524019cbcede27de15ece8ffef1d5091716ccc5402fb96cc1fb75f6535abf"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1310bb7fbc6a6a16920a1011005acc85592f00f4d205bbf1a3058e1c4b23565f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a919f80a7f73a20c6f5a743f23335722b06b3dc2f703910f1dee242232cfc838"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e9d7ad8fc5871a82447eb532cddc27c808f5f1dbabb30791c5359edfdf3aa86f"
  end

  depends_on "rust" => :build
  # Rio does work for Linux although it requires a specification of which
  # window manager will be used (x11 or wayland) otherwise will not work.
  depends_on :macos

  conflicts_with "rasterio", because: "both install `rio` binaries"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "frontends/rioterm")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rio --version")

    system bin/"rio", "--write-config", testpath/"rio.toml"
    assert_path_exists testpath/"rio.toml"
  end
end
