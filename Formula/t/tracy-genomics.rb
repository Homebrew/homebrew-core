class TracyGenomics < Formula
  desc "Basecalling, alignment, assembly and deconvolution of Sanger chromatograms"
  homepage "https://www.gear-genomics.com/docs/tracy/"
  url "https://github.com/gear-genomics/tracy/archive/refs/tags/v0.10.2.tar.gz"
  sha256 "d25aadc957fe37433d5f4e14e8ae87399a849991da78602ae425fb67b1e5cc90"
  license "BSD-3-Clause"
  head "https://github.com/gear-genomics/tracy.git", branch: "main"

  bottle do
    rebuild 2
    manifest_sha256 "eed14ccd7d927a4f281b7fd2138ef6b67b061ca1e7ea58f5530c968c535b64e8"
    sha256 cellar: :any, arm64_golden_gate: "7cc470153733a93eedece63262c46032f19e28f5f9fcd95c4a61326762fac475"
    sha256 cellar: :any, arm64_tahoe:       "187a500f7b71709eddb06a5287a6baef46d3192e45d6a3d623a48f3794053024"
    sha256 cellar: :any, arm64_sequoia:     "72006944e5ae05feeb00eab2487316ed0879cc8c94b018c76ace17f2422aca16"
    sha256 cellar: :any, arm64_linux:       "d1ef5e546797f737d3ae40ffc40f67e690c8d176a20d7f18dbee28922ee305ec"
    sha256 cellar: :any, x86_64_linux:      "c9fc878953b5bcef769a8a0edc49d14e38ee769fa91b9e7e5ba7b0bc185004e6"
  end

  depends_on "boost"
  depends_on "htslib"

  conflicts_with "tracy", because: "both install `tracy` binaries"

  deny_network_access!

  def install
    ENV.append "LDFLAGS", "-Wl,-dead_strip_dylibs" if OS.mac? # strip linkage to indirect deps

    system "make", "src/tracy",
           "HTSLIBINCDIR=#{formula_opt_include("htslib")}",
           "HTSLIBLIBDIR=#{formula_opt_lib("htslib")}",
           "BOOSTINCDIR=#{formula_opt_include("boost")}",
           "BOOSTLIBDIR=#{formula_opt_lib("boost")}"
    bin.install "src/tracy"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tracy --version")

    (testpath/"ref.fa").write ">chr1\n#{"ACGT" * 20}\n"
    system formula_opt_bin("htslib")/"bgzip", "ref.fa"

    system bin/"tracy", "index", "ref.fa.gz"
    assert_path_exists testpath/"ref.fa.fmi"
  end
end
