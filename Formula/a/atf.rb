class Atf < Formula
  desc "Automated testing framework"
  homepage "https://github.com/freebsd/atf"
  url "https://github.com/freebsd/atf/archive/refs/tags/atf-0.27.1.tar.gz"
  sha256 "385e474956125add011b108f0b57bf09213ac7525c5726888a6badbbc386ab14"
  license "BSD-2-Clause"
  compatibility_version 1
  head "https://github.com/freebsd/atf.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "cb30ac91cf6cbf2df66b7944a3e6c0ad6a886f1bad62bb77227ab9a62720152a"
    sha256 arm64_golden_gate: "ec42dee01a82084ffaaa3441fc7f708297d01e1bbc7cdf2f60dc6e93eca60768"
    sha256 arm64_tahoe:       "b713edc5713a7673d3c3cd326a373aa99708ad28901963efa4609a7c651ac676"
    sha256 arm64_sequoia:     "9c4734029237b0a47ad6c027483e1a01151608512e0d7eb76d943ab98bf81343"
    sha256 arm64_linux:       "f1194c5cc105876650217818be4a4b61372c7da2dce7fed2a3fe543de1784184"
    sha256 x86_64_linux:      "3e0c9e25376a8ea6efefe19145ca604bbd945587ae8e857fc6f231e79ced1de3"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build

  deny_network_access!

  def install
    system "glibtoolize", "--force", "--install"
    system "autoreconf", "--force", "--install", "--verbose"

    system "./configure", "--disable-dependency-tracking",
                          "--prefix=#{prefix}",
                          "--sysconfdir=#{etc}"
    system "make"
    ENV.deparallelize
    system "make", "install"
  end

  test do
    (testpath/"test.sh").write <<~SH
      #!/usr/bin/env atf-sh
      echo test
      exit 0
    SH
    system "bash", "test.sh"
  end
end
