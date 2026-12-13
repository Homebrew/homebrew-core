class Redstore < Formula
  desc "Lightweight RDF triplestore powered by Redland"
  homepage "https://www.aelius.com/njh/redstore/"
  url "https://www.aelius.com/njh/redstore/redstore-0.5.4.tar.gz"
  sha256 "58bd65fda388ab401e6adc3672d7a9c511e439d94774fcc5a1ef6db79c748141"
  license "GPL-3.0-or-later"

  livecheck do
    url :homepage
    regex(/href=.*?redstore[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "73840aac3bd29e84c18a5642e14d616662c75e27efd584213603e86e75ccbe0d"
    sha256 cellar: :any, arm64_golden_gate: "41955e3b7691542aacab9edf4f06fa9700df1c2d7b744c42b749765611e15dd9"
    sha256 cellar: :any, arm64_tahoe:       "6fb55f6264de6f2b5836d996f29e82c363736ac316c11266ed9ce7aef99aa4ea"
    sha256 cellar: :any, arm64_sequoia:     "18b7383e083d510b295bf4d900cbac2b5f4b6cdd3c2cb9e9cb345937c3a2329c"
    sha256 cellar: :any, arm64_linux:       "68fdc72da2658f6893e0a2ee8dd18adecaec7198b8d18b3fb5ac7a78e6dd7389"
    sha256 cellar: :any, x86_64_linux:      "b8107ed44fa923b6997664288dccf2b7ac910537ea01914aab6f259a3ff558b7"
  end

  depends_on "pkgconf" => :build
  depends_on "raptor"
  depends_on "rasqal"
  depends_on "redland"

  deny_network_access!

  def install
    # Fix compile with newer Clang
    ENV.append_to_cflags "-Wno-implicit-function-declaration" if DevelopmentTools.clang_build_version >= 1403

    ENV.append "CFLAGS", "-D_GNU_SOURCE" unless OS.mac?

    args = []
    # Help old config scripts identify arm64 linux
    args << "--build=aarch64-unknown-linux-gnu" if OS.linux? && Hardware::CPU.arm64?

    system "./configure", *args, *std_configure_args
    system "make", "install"
  end

  test do
    output = shell_output("#{bin}/redstore --help 2>&1", 1)
    assert_match "RedStore version #{version}", output
  end
end
