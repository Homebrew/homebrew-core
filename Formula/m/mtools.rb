class Mtools < Formula
  desc "Tools for manipulating MSDOS files"
  homepage "https://www.gnu.org/software/mtools/"
  url "https://ftpmirror.gnu.org/mtools/mtools-4.0.51.tar.gz"
  mirror "https://ftp.gnu.org/gnu/mtools/mtools-4.0.51.tar.gz"
  sha256 "368d0b601724513f14feed232c4deba0cf24167fdab58dd5eb3f5938e42fb817"
  license "GPL-3.0-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "a97cabcb56e9e9033aebe2cb8bb3c8b184582a1b592870b05c5991bf15f3901b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b0044682a5c8393c805681021c0ddb57b315f2017f8efecffa21a733fda673f0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "295c8b94a223fe208e81aaad018938fe0fad842caa7e72a0ed929ad7ecc850b2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "41676c27d10361c19bc6d436c7fb1c8ca5cc4a3469970117ae4140ade3080fd4"
    sha256 cellar: :any,                 arm64_linux:       "0805daa122958f87d5272f1bc0386ee94af9dc6267c5fe4927491ba2e4e1c913"
    sha256 cellar: :any,                 x86_64_linux:      "487bdb17898182d2ee904fd12c6e47c3ba4de418ad0b7abf347e624c358bd014"
  end

  conflicts_with "mcat", because: "both install `mcat` binaries"
  conflicts_with "multimarkdown", because: "both install `mmd` binaries"

  deny_network_access!

  def install
    args = %W[
      --disable-debug
      --prefix=#{prefix}
      --sysconfdir=#{etc}
      --without-x
    ]
    args << "LIBS=-liconv" if OS.mac?

    # The mtools configure script incorrectly detects stat64. This forces it off
    # to fix build errors on Apple Silicon. See stat(6) and pv.rb.
    ENV["ac_cv_func_stat64"] = "no" if Hardware::CPU.arm?

    system "./configure", *args
    system "make"
    ENV.deparallelize
    system "make", "install"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mtools --version")
  end
end
