class Ngt < Formula
  desc "Neighborhood graph and tree for indexing high-dimensional data"
  homepage "https://github.com/NGT-labs/NGT"
  url "https://github.com/NGT-labs/NGT/archive/refs/tags/v2.9.2.tar.gz"
  sha256 "860deaf8d4405bec8f3f87b9d042e19e416a78e19bcd6602d8705c3ccb845a84"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "485bdf1481a068da6bb5fd734a764423448c538c2a7fef050f2d8a418b1c8627"
    sha256 cellar: :any, arm64_golden_gate: "afb47754f127dbeb2d93d1a999ba661c7c0c60f3bbaf3f20dc83328d0b7b2bfa"
    sha256 cellar: :any, arm64_tahoe:       "1968e9c2675a7437103aa75f534e94beda9e4013642c86957f02df3caf7d1904"
    sha256 cellar: :any, arm64_sequoia:     "df22119df9dfd9e93fc065a87417201e107971d01be2b1bccead75ec60626d9e"
    sha256 cellar: :any, arm64_linux:       "f7780239ac5af343516f4bac8dbc20cefbd450292e56d116563e6252c16c31e3"
    sha256 cellar: :any, x86_64_linux:      "482fa46a601e60dbb080592d86e45e31cbed22fa22c1c0b785aaf99b2b4c4a23"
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
