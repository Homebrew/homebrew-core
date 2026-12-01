class Atf < Formula
  desc "Automated testing framework"
  homepage "https://github.com/freebsd/atf"
  url "https://github.com/freebsd/atf/archive/refs/tags/atf-0.27.0.tar.gz"
  sha256 "0aba628d822f5d87e7cad174a1c7b5cb719eaa65b9b31e6d0ce113028de67908"
  license "BSD-2-Clause"
  compatibility_version 1
  head "https://github.com/freebsd/atf.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "21950612d60558d2bc2e10cd711391585495e1aac3fc4ae8a0aa072ec48e667f"
    sha256 arm64_golden_gate: "f46f2ce01493639a580362370da5133031b7cff4ad6c80c9f3db065f73b93b4a"
    sha256 arm64_tahoe:       "9897f29bdf8cea1710c4f41751ba0203284659ea18b366f8e576406dfbc6a253"
    sha256 arm64_sequoia:     "9900419c699f6ed5eb2638c8097609d4b6ce97e736d6c152e0fa06dbf12fc835"
    sha256 arm64_linux:       "08c73f5be355bc83ae7bb9e090ce436a87b540633ff3ac5bd901595cd77009ea"
    sha256 x86_64_linux:      "c56eb5ec3a6d6374ae26bfae165bc7ab17da7e9e4065fa0907e4f55b728436ef"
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
