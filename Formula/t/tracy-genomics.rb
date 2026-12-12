class TracyGenomics < Formula
  desc "Basecalling, alignment, assembly and deconvolution of Sanger chromatograms"
  homepage "https://www.gear-genomics.com/docs/tracy/"
  url "https://github.com/gear-genomics/tracy/archive/refs/tags/v0.10.2.tar.gz"
  sha256 "d25aadc957fe37433d5f4e14e8ae87399a849991da78602ae425fb67b1e5cc90"
  license "BSD-3-Clause"
  revision 1
  head "https://github.com/gear-genomics/tracy.git", branch: "main"

  bottle do
    manifest_sha256 "9766f8a0aa39f43f74e3c5117b553d0242a31ed0561847c74f0f66064ce444d5"
    sha256 cellar: :any, arm64_golden_gate: "1ff2dd8be09d65adc50eed3743064f6fe836c62bf4ada2ea3f75905764dceef6"
    sha256 cellar: :any, arm64_tahoe:       "6110d0350c81c838fd938cc86174710525c22305b369320724b9ce6b0664976f"
    sha256 cellar: :any, arm64_sequoia:     "172cca0b2d9581d85b14ee3b4e512f5d95f0880d0c04942ab39c3c67c15e1c39"
    sha256 cellar: :any, arm64_linux:       "10cdd25d8598f041d4edb4b599f418f63597665dd9a97af857f04659051330e7"
    sha256 cellar: :any, x86_64_linux:      "31f9973087ab7510b35f93e45f3f40120a09e6a4b26c8b8aaabb4e4634ba4552"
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
