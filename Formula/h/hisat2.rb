class Hisat2 < Formula
  include Language::Python::Shebang

  desc "Graph-based alignment to a population of genomes"
  homepage "https://daehwankimlab.github.io/hisat2/"
  url "https://github.com/DaehwanKimLab/hisat2/archive/refs/tags/v2.2.3.tar.gz"
  sha256 "b53107422e5b44ebea4b20b1a77bb9e240d6b92d654fcd7e6a6ab5d1aae86c45"
  license "GPL-3.0-or-later"
  head "https://github.com/DaehwanKimLab/hisat2.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "498998c7337c0277be100a9e602e9340a768f71defb5f3f3e3004317852169ee"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "614df058b1e66dd7596e44fe916569a1ed85ea8fa47f37dd38b72687410a1433"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f14e4b7a5d535c5f200fa8ba0a90a202fe914246c1b7b3e4492137908b46eecd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6b16690a0a82a37ff5404903e2599d579a45a724e1d9e7d17753c01e887d9b22"
    sha256 cellar: :any,                 arm64_linux:       "2666909448a9ab600cbd84cf69af00e3e5fe77d5fbf8e351e98b48ab026350e7"
    sha256 cellar: :any,                 x86_64_linux:      "5717939faafe63fbb13dca63ac95fa479074f4ed9410c548f09f595402bde771"
  end

  depends_on "python@3.15"

  deny_network_access!

  def install
    system "make"
    # Reject images so the glob does not pick up HISAT2*.png on
    # case-insensitive filesystems.
    bin.install "hisat2", Dir["hisat2-*"].grep_v(/\.png$/), Dir["hisat2_*.py"]
    rewrite_shebang detected_python_shebang, *bin.children
    doc.install Dir["docs/*"]
    pkgshare.install "example", "scripts"
  end

  test do
    system bin/"hisat2-build", pkgshare/"example/reference/22_20-21M.fa", "genome_index"
    assert_path_exists testpath/"genome_index.1.ht2"

    output = shell_output("#{bin}/hisat2 -f -x genome_index " \
                          "-U #{pkgshare}/example/reads/reads_1.fa -S out.sam 2>&1")
    assert_match "100.00% overall alignment rate", output
    assert_match "SN:22:20000001-21000000", (testpath/"out.sam").read
  end
end
