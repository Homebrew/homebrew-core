class Delly < Formula
  desc "Structural variant discovery by paired-end and split-read analysis"
  homepage "https://github.com/dellytools/delly"
  url "https://github.com/dellytools/delly/archive/refs/tags/v2.8.5.tar.gz"
  sha256 "0a810127b4766d2b19b5a096bfdca037303a7363c38489c42e50225d505510a9"
  license "BSD-3-Clause"
  revision 1
  head "https://github.com/dellytools/delly.git", branch: "main"

  bottle do
    manifest_sha256 "9c2b0ea60f8f4f432dfbb90ab9db7f6b3cdc04ec1d561247016bc57470c44519"
    sha256 cellar: :any, arm64_golden_gate: "bd7515f7eb6716bf667bfcca4a156d44cad964edce7f38f56bd587928f555a21"
    sha256 cellar: :any, arm64_tahoe:       "a70aedbd3bafbb5675ad025667b9d43b2523799b6c38ff74f6f439b52239321c"
    sha256 cellar: :any, arm64_sequoia:     "7dd22606d9280cbbb46f60ab7a27d96397fe9a9b5026c457017582309d335e65"
    sha256 cellar: :any, arm64_linux:       "1ac6f71b295b51667f81c6e833faa55dd85f215004e8147843ff046fb5723723"
    sha256 cellar: :any, x86_64_linux:      "be19b7e4886adf2cc70466561413fd74dc7711f625c5b91049a9995ac0fec77a"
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
