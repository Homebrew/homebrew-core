class Delly < Formula
  desc "Structural variant discovery by paired-end and split-read analysis"
  homepage "https://github.com/dellytools/delly"
  url "https://github.com/dellytools/delly/archive/refs/tags/v2.8.5.tar.gz"
  sha256 "0a810127b4766d2b19b5a096bfdca037303a7363c38489c42e50225d505510a9"
  license "BSD-3-Clause"
  revision 1
  head "https://github.com/dellytools/delly.git", branch: "main"

  bottle do
    manifest_sha256 "485b6b35087e0cb7aeac4700e508d548c3b6776c2f302f8efdf1f6cb1046cddd"
    sha256 cellar: :any, arm64_golden_gate: "e66601569bc26eeaf4714a81e654dbc6a156354e55f88dcdbecdcea1c1ef38d9"
    sha256 cellar: :any, arm64_tahoe:       "1c9de1620c13c8737e9abf42f4a82053fa5957a53d2871e412a174581c0ee08b"
    sha256 cellar: :any, arm64_sequoia:     "769da9cd9ca408755e14d8f1df1c544f3172ed536429e81d57ea56714b2a34dd"
    sha256 cellar: :any, arm64_linux:       "6c41f4fe82c4a13159c0155ee0f4d1b6f6b03a6983ada0a5abb80aa2690be9b1"
    sha256 cellar: :any, x86_64_linux:      "f68ab47a66b4bd77445cc4f232faedd05af1d8d25cc21ddd699d1f3033aed654"
  end

  depends_on "boost"
  depends_on "htslib"

  deny_network_access!

  def install
    ENV.append "LDFLAGS", "-Wl,-dead_strip_dylibs" if OS.mac? # reduce overlinking

    system "make", "src/delly",
           "HTSLIBINCDIR=#{formula_opt_include("htslib")}",
           "HTSLIBLIBDIR=#{formula_opt_lib("htslib")}",
           "BOOSTINCDIR=#{formula_opt_include("boost")}",
           "BOOSTLIBDIR=#{formula_opt_lib("boost")}"
    bin.install "src/delly"
    pkgshare.install %w[example R scripts]
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/delly --version 2>&1")
    system bin/"delly", "lr", "-g", pkgshare/"example/ref.fa", "-o", testpath/"lr.bcf", pkgshare/"example/lr.bam"
    assert_path_exists testpath/"lr.bcf"
  end
end
