class Augustus < Formula
  desc "Predict genes in eukaryotic genomic sequences"
  homepage "https://bioinf.uni-greifswald.de/augustus/"
  url "https://github.com/Gaius-Augustus/Augustus/archive/refs/tags/v3.6.0.tar.gz"
  sha256 "d1c50bb2b2f79c86c1dfa4ef52a5a082d9f4f24cf28f9a3e181207e80eac8757"
  license "Artistic-1.0"
  revision 1
  head "https://github.com/Gaius-Augustus/Augustus.git", branch: "master"

  bottle do
    manifest_sha256 "9e2a6bd71867b986a5eed60e7556fe9fc7ee1e70591b5b9f3809fe7292992559"
    sha256 cellar: :any, arm64_golden_gate: "49212cf96eacd905b1b05f4d414ddc46b007ac7d955fe9ed9449f43eb274230a"
    sha256 cellar: :any, arm64_tahoe:       "e8b5637282efe30eedc60ca38a1b007b9dd82a699cd36694e5c274254d4dca58"
    sha256 cellar: :any, arm64_sequoia:     "3b87cdf755e844ee03ec462483c9464c8f094325f0979208ec4471d625f46689"
    sha256 cellar: :any, arm64_linux:       "c2295f75976435e4527ca66fe77d92cc81d261fc88c0ff97a825c5f34985da84"
    sha256 cellar: :any, x86_64_linux:      "65db73f94c1db9283730cbbe89aa591f5dc5c9e0c346bf2431881c5814be127c"
  end

  depends_on "bamtools"
  depends_on "boost"
  depends_on "htslib"

  uses_from_macos "python" => :build

  deny_network_access!

  def install
    # Compile executables for macOS. Tarball ships with executables for Linux.
    system "make", "clean"

    ENV.append "CXXFLAGS", "-std=c++14"

    system "make", "COMPGENEPRED=false",
                   "INCLUDE_PATH_BAMTOOLS=-I#{formula_opt_include("bamtools")}/bamtools",
                   "LIBRARY_PATH_BAMTOOLS=-L#{formula_opt_lib("bamtools")}",
                   "INCLUDE_PATH_HTSLIB=-I#{formula_opt_include("htslib")}/htslib",
                   "LIBRARY_PATH_HTSLIB=-L#{formula_opt_lib("htslib")}"

    # Set PREFIX to prevent symlinking into /usr/local/bin/
    (buildpath/"tmp/bin").mkpath
    system "make", "install", "INSTALLDIR=#{prefix}", "prefix=#{buildpath}/tmp"

    bin.env_script_all_files libexec/"bin", AUGUSTUS_CONFIG_PATH: prefix/"config"
    pkgshare.install "examples"
  end

  test do
    (testpath/"test.fasta").write <<~EOS
      >U00096.2:1-70
      AGCTTTTCATTCTGACTGCAACGGGCAATATGTCTCTGTGTGGATTAAAAAAAGAGTGTCTGATAGCAGC
    EOS
    cmd = "#{bin}/augustus --species=human test.fasta"
    assert_match "Predicted genes", shell_output(cmd)

    cp pkgshare/"examples/example.fa", testpath
    cp pkgshare/"examples/profile/HsDHC.prfl", testpath
    cmd = "#{bin}/augustus --species=human --proteinprofile=HsDHC.prfl example.fa 2> /dev/null"
    assert_match "HS04636	AUGUSTUS	gene	966	6903	1	+	.	g1", shell_output(cmd)
  end
end
