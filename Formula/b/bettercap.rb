class Bettercap < Formula
  desc "Swiss army knife for network attacks and monitoring"
  homepage "https://www.bettercap.org/"
  url "https://github.com/bettercap/bettercap/archive/refs/tags/v2.43.0.tar.gz"
  sha256 "c1772beb2c1ec22b697d344a88d8247263a2f9df8396167000e4c9c98495ead5"
  license "GPL-3.0-only"
  head "https://github.com/bettercap/bettercap.git", branch: "master"

  bottle do
    manifest_sha256 "cc8607f2bfb7d59bf2eeab9c0df101233dcb619bf34db91b8a88b995acfac0b8"
    sha256 cellar: :any, arm64_golden_gate: "78188313dae0ed6b5556870869178ef82aa873da882956dc374a5da996c4b3dc"
    sha256 cellar: :any, arm64_tahoe:       "672ad49cb76703f95a118648426f249350628a91db30c12a0d5fa59b50df88a1"
    sha256 cellar: :any, arm64_sequoia:     "103f1bf2454bec09ba37b1316fc91ff57a18601a0c84b104347f03e062c018f8"
    sha256 cellar: :any, arm64_linux:       "35293dd6c7d557962e9a7a917255573cbd1020328168d489cadce960b873b9e5"
    sha256 cellar: :any, x86_64_linux:      "bd7fbbefb14a99a575955550ba5cdbc2c94a31bc6f3662c7b08cc0fd65fa8f05"
  end

  depends_on "go" => :build
  depends_on "pkgconf" => :build
  depends_on "libusb"

  uses_from_macos "libpcap"

  on_linux do
    depends_on "libnetfilter-queue"
  end

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?
    system "make", "build"
    bin.install "bettercap"
  end

  def caveats
    <<~EOS
      bettercap requires root privileges so you will need to run `sudo bettercap`.
      You should be certain that you trust any software you grant root privileges.
    EOS
  end

  test do
    expected = if OS.mac?
      "Operation not permitted"
    else
      "Permission Denied"
    end
    assert_match expected, shell_output("#{bin}/bettercap 2>&1", 1)
  end
end
