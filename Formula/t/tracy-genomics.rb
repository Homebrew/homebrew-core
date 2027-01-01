class TracyGenomics < Formula
  desc "Basecalling, alignment, assembly and deconvolution of Sanger chromatograms"
  homepage "https://www.gear-genomics.com/docs/tracy/"
  url "https://github.com/gear-genomics/tracy/archive/refs/tags/v0.10.2.tar.gz"
  sha256 "d25aadc957fe37433d5f4e14e8ae87399a849991da78602ae425fb67b1e5cc90"
  license "BSD-3-Clause"
  revision 1
  head "https://github.com/gear-genomics/tracy.git", branch: "main"

  bottle do
    manifest_sha256 "7976aa87475cdbb95e61cb69f086b8424bca68b0ff4d987808d6478ca7138306"
    sha256 cellar: :any, arm64_golden_gate: "d06bf30c95edf31af9edb8ea3a769bfa72e6fdf59e774497e40cc07e2303ef38"
    sha256 cellar: :any, arm64_tahoe:       "b232026465c6b97a481ee695d9b0589a1babdfd596d9b4864b601002814c47d3"
    sha256 cellar: :any, arm64_sequoia:     "53c127881f1718efa772e5763a94c9239df8b77860ea41a49d5571501f875ef5"
    sha256 cellar: :any, arm64_linux:       "812c45965aafe48518b9566be32ad06f2a028124caefd144447f1713e3b65832"
    sha256 cellar: :any, x86_64_linux:      "e99cc07c33b1b7415a43fa9aa6c8c66b5dbb717396775b63b69f90c072939db1"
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
