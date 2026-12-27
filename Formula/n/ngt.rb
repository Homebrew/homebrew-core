class Ngt < Formula
  desc "Neighborhood graph and tree for indexing high-dimensional data"
  homepage "https://github.com/NGT-labs/NGT"
  url "https://github.com/NGT-labs/NGT/archive/refs/tags/v2.9.3.tar.gz"
  sha256 "9fdb6778b3a24e7cfa9a9f8cff345cdc370c8614f9d623890eb345c5755f0ac0"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "40c642f2cd38e8ea9b506a8a6ad1c15e0116c45f40f5f76fd483669339230b2e"
    sha256 cellar: :any, arm64_golden_gate: "017f6933d905fa8f2e94e61755ea50a0cd94299a22fe37cd02984e37c95a4f5e"
    sha256 cellar: :any, arm64_tahoe:       "6ebca4fa1ad9c63fc46142490e46e59554db55dcc0c2f782003428534dfc3faa"
    sha256 cellar: :any, arm64_sequoia:     "d10d5461e100bf103c5a9569b668c182b7b7f16723954d198598d79805bcd22a"
    sha256 cellar: :any, arm64_linux:       "a81a6f30518a9c19f9f2fafefa11210b57a2acbfa71e59b95d44a3d6adc15b3c"
    sha256 cellar: :any, x86_64_linux:      "8f930cc5bf2f6b4c7190670ba4fce59663efd2d2da85fcaf1781270a4ab31fe0"
  end

  depends_on "cmake" => :build

  on_macos do
    depends_on "libomp"
  end

  on_linux do
    depends_on "openblas"
  end

  deny_network_access!

  def install
    args = %W[
      -DCMAKE_INSTALL_RPATH=#{rpath}
      -DNGT_BFLOAT_DISABLED=ON
      -DNGT_MARCH_NATIVE_DISABLED=ON
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    pkgshare.install "data"
  end

  test do
    cp_r (pkgshare/"data"), testpath
    system bin/"ngt", "-d", "128", "-o", "c", "create", "index", "data/sift-dataset-5k.tsv"
  end
end
