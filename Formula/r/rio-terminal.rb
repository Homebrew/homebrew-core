class RioTerminal < Formula
  desc "Hardware-accelerated GPU terminal emulator powered by WebGPU"
  homepage "https://rioterm.com/"
  url "https://github.com/raphamorim/rio/archive/refs/tags/v0.6.1.tar.gz"
  sha256 "ed7f0c1b1dd74336fee0ba95420ff8fe4321dca43f61fb3824b9a3e82580e31c"
  license "MIT"
  head "https://github.com/raphamorim/rio.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "320c9ab527dddcf4d1067cfa37e2c57368c3d23ac57f37b16179398c82aa75d7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ff7e818e385b4ffc43c24ccd36ff8e50493bf27bccd9d74ffbab3a1b74d80dae"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "65ccf8b67a0a7e26ce5ea69178ee4831139d914aa39bc66c8ea0e749b77f2027"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d1afd6be54019395a12a6009e46c59a99d33fd01fd72e1388b1c40842f9ee833"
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
