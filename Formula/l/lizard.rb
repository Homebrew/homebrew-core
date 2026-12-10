class Lizard < Formula
  desc "Efficient compressor with very fast decompression"
  homepage "https://github.com/inikep/lizard"
  url "https://github.com/inikep/lizard/archive/refs/tags/v2.2.tar.gz"
  sha256 "5415fe5d5e54e7075ba482f65e6a227375c4d2c50e5323efc904e447fc85310c"
  license all_of: ["BSD-2-Clause", "GPL-2.0-or-later"]
  version_scheme 1

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "8e7c2103763869541ea60e02c74bb5d3bdcfe23a6302a1bef95d50dda8fc93e9"
    sha256 cellar: :any, arm64_golden_gate: "b1974b85646823029d64076792d088cd398a9695730a02db6584785790266942"
    sha256 cellar: :any, arm64_tahoe:       "3b19eccedb3c2a02dea8d4f104f33719f8c281a5e1384583486bdbdd42358df2"
    sha256 cellar: :any, arm64_sequoia:     "e4a36861dea5294960084b556bdfe442863ee65a6818052af32097acd4cd7a79"
    sha256 cellar: :any, arm64_linux:       "cc2a4c80e7811d73518525d41f705292e01c58cd14cddb9316185b6612c15b0b"
    sha256 cellar: :any, x86_64_linux:      "24fedd9376f6b1a880cf495b3fb4b49dd5da4011fbbcdc2b111bd3ff22f02521"
  end

  conflicts_with "lizard-analyzer", because: "both install `lizard` binaries"

  deny_network_access!

  def install
    system "make", "PREFIX=#{prefix}", "install"
    cd "examples" do
      system "make"
      (pkgshare/"tests").install "ringBufferHC", "ringBuffer", "lineCompress", "doubleBuffer"
    end
  end

  test do
    (testpath/"tests/test.txt").write <<~EOS
      Homebrew is a free and open-source software package management system that simplifies the installation
      of software on Apple's macOS operating system and Linux. The name means building software on your Mac
      depending on taste. Originally written by Max Howell, the package manager has gained popularity in the
      Ruby on Rails community and earned praise for its extensibility. Homebrew has been recommended for its
      ease of use as well as its integration into the command line. Homebrew is a non-profit project member
      of the Software Freedom Conservancy, and is run entirely by unpaid volunteers.
    EOS

    cp_r pkgshare/"tests", testpath
    cd "tests" do
      system "./ringBufferHC", "./test.txt"
      system "./ringBuffer", "./test.txt"
      system "./lineCompress", "./test.txt"
      system "./doubleBuffer", "./test.txt"
    end
  end
end
