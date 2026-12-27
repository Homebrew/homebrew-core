class Libhdhomerun < Formula
  desc "C library for controlling SiliconDust HDHomeRun TV tuners"
  homepage "https://github.com/Silicondust/libhdhomerun"
  url "https://download.silicondust.com/hdhomerun/libhdhomerun_20261212.tgz"
  sha256 "a2e02fb74096a029fc6456f6a2c3f2efcbbd4d3d0ac5e9c55e949444ab4e6f42"
  license "LGPL-2.1-or-later"

  livecheck do
    url "https://download.silicondust.com/hdhomerun/libhdhomerun.tgz"
    regex(/libhdhomerun[._-]v?(\d+(?:\.\d+)*)\.t/i)
    strategy :header_match
  end

  bottle do
    manifest_sha256 "503603b0420afa0fbd92ff3e89e225fd7774af52505fa024cb1a1503bc9a7525"
    sha256 cellar: :any, arm64_golden_gate: "5b36aef6a93ba7d27aa42b31fa23a12b451688ea036046d343457020e5e74ee8"
    sha256 cellar: :any, arm64_tahoe:       "06c2be99a53ffaa5124b8fde1f3cfd18b1aed2f4bf713eace503bfeed3988234"
    sha256 cellar: :any, arm64_sequoia:     "6c6e96320dcdf1700b0f9b113682aadd7deae41b5e400d25efb9a313a5f077e3"
    sha256 cellar: :any, arm64_linux:       "2195d85b22366fd81cda0e1c49f11f6122d3971de1edebfb675607709709248a"
    sha256 cellar: :any, x86_64_linux:      "691f514dd43a06847d33aa4e1776ab0a566758650cea4a440413f79ba3b133fa"
  end

  allow_network_access! :test

  def install
    suffix = if OS.mac?
      Hardware::CPU.arm? ? "_arm64" : "_x64"
    else
      ""
    end

    targets = ["hdhomerun_config#{suffix}", shared_library("libhdhomerun#{suffix}")]

    system "make", *targets
    bin.install "hdhomerun_config#{suffix}" => "hdhomerun_config"
    lib.install shared_library("libhdhomerun#{suffix}") => shared_library("libhdhomerun")
    include.install Dir["hdhomerun*.h"]
  end

  test do
    # Devices may be found or not found, with differing return codes
    discover = pipe_output("#{bin}/hdhomerun_config discover")
    assert_match(/no devices found|hdhomerun device|found at/, discover)
  end
end
