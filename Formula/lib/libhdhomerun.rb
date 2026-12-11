class Libhdhomerun < Formula
  desc "C library for controlling SiliconDust HDHomeRun TV tuners"
  homepage "https://github.com/Silicondust/libhdhomerun"
  url "https://download.silicondust.com/hdhomerun/libhdhomerun_20261204.tgz"
  sha256 "75882951e4be9f558ad43706f2818cf1e87ba4fb46b01b468f5401d6a3e1bc11"
  license "LGPL-2.1-or-later"

  livecheck do
    url "https://download.silicondust.com/hdhomerun/libhdhomerun.tgz"
    regex(/libhdhomerun[._-]v?(\d+(?:\.\d+)*)\.t/i)
    strategy :header_match
  end

  bottle do
    manifest_sha256 "aa380164db975861aefa4e5e4c87d1817ba4cc44067a4db673be3c50cbbc8139"
    sha256 cellar: :any, arm64_golden_gate: "48588db6b406b837e87903708ebec9315d3a51c59e06babcdf993e27fac27379"
    sha256 cellar: :any, arm64_tahoe:       "a7a3aabc30db90993644318c225b5779b12b77174a7720a46790c9c55fab1eba"
    sha256 cellar: :any, arm64_sequoia:     "97ddc163096ea9a6530d7521e35d7b4bf9496c0b73d3b7eb091f563b775f7014"
    sha256 cellar: :any, arm64_linux:       "d7fe0c9b2a0d43d2597c395c854fe39e6cec16bd21ec6559ff32eafaef9423f2"
    sha256 cellar: :any, x86_64_linux:      "94438c268fe4cc930429e686f5f756b32391e2d58612da913df75b6a70345a3f"
  end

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
