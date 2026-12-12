class Alembic < Formula
  desc "Open computer graphics interchange framework"
  homepage "http://www.alembic.io/"
  url "https://github.com/alembic/alembic/archive/refs/tags/1.8.13.tar.gz"
  sha256 "cbef011ec3db5f5a003bde073660a34f245178a235d2c459d1bc302c1553eea7"
  license "BSD-3-Clause"
  compatibility_version 1
  head "https://github.com/alembic/alembic.git", branch: "master"

  bottle do
    manifest_sha256 "87642032a514c29fa77d30aea99062d21030aa74946a50218b0253968fa80c3e"
    sha256 cellar: :any, arm64_golden_gate: "ee4fb64d24d601a5a2f390b5c31b9a404a3717bda15bd0208350c2077e1600d4"
    sha256 cellar: :any, arm64_tahoe:       "641052e0d11850cc7ffe3df3458ad869c7e58524ff92ed2ef559a6d9c4b04ed8"
    sha256 cellar: :any, arm64_sequoia:     "45c8ca824a74bfa72b879fe761a9171e36dafadd6f11bd55fa9c647b54607afc"
    sha256 cellar: :any, arm64_linux:       "04e7621a746fe4ed2832853584c0575d18159e80c023b3a3c8fa2e23684ad6e7"
    sha256 cellar: :any, x86_64_linux:      "84feed171b4a62682b71234829398a1902cba9de857243a5ce7ed2d4a78865c0"
  end

  depends_on "cmake" => :build
  depends_on "hdf5"
  depends_on "imath"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    args = %w[
      -DUSE_PRMAN=OFF
      -DUSE_ARNOLD=OFF
      -DUSE_MAYA=OFF
      -DUSE_PYALEMBIC=OFF
      -DUSE_HDF5=ON
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    pkgshare.install "prman/Tests/testdata/cube.abc"
  end

  test do
    assert_match "root", shell_output("#{bin}/abcls #{pkgshare}/cube.abc")
  end
end
