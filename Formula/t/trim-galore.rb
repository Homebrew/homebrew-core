class TrimGalore < Formula
  desc "Quality and adapter trimming for FastQ sequencing reads"
  homepage "https://github.com/FelixKrueger/TrimGalore"
  url "https://github.com/FelixKrueger/TrimGalore/archive/refs/tags/v2.7.0.tar.gz"
  sha256 "b7b8652521e1b75deca4ac49dc87e945ddca1f719c34c5337689f47e1cdbbf50"
  license "GPL-3.0-only"
  head "https://github.com/FelixKrueger/TrimGalore.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "da6682d42351554f6805b81b7cd6c9a5c92ba29db9367fd391c2c06c21fd27ae"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "70b9f20afeea89b456561fbb47cd3554d83880a8aa2148342824657d8d6cc8ca"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c0e0b6d8f1eaaa75f1e60b103d26e0f6add841e55c26b3a7d466a4a7401c4e39"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8edcedcdf7024fc36bbe0c630897435f7a134ec8b7e18677c9ed37eb45112597"
    sha256 cellar: :any,                 arm64_linux:       "d5314a545b3a729056eea914cd6b03ada846d021afb8094c3bd062fa0d7172bf"
    sha256 cellar: :any,                 x86_64_linux:      "4454534aa2c065e9a055829cfb6ff4a300c4279236d4c6cb6fadfe078e71692d"
  end

  depends_on "rust" => :build

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/trim_galore --version")

    (testpath/"reads.fq").write "@r1\n#{"A" * 30}AGATCGGAAGAGC\n+\n#{"I" * 43}\n"
    system bin/"trim_galore", "--dont_gzip", testpath/"reads.fq"
    assert_path_exists testpath/"reads_trimmed.fq"
  end
end
