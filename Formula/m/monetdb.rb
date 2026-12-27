class Monetdb < Formula
  desc "Column-store database"
  homepage "https://www.monetdb.org/"
  url "https://www.monetdb.org/downloads/sources/Dec2025-SP5/MonetDB-11.55.11.tar.xz"
  sha256 "a078e6b2a97c5a586703875d95155e7dcd1145799d66eee8baa516beb7db46bb"
  license "MPL-2.0"
  head "https://www.monetdb.org/hg/MonetDB", using: :hg

  livecheck do
    url "https://www.monetdb.org/downloads/sources/archive/"
    regex(/href=.*?MonetDB[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "a9ed0ca8151074ee8aa2b3a91625f6128eb7fd87471e5b0894223906006f4fbb"
    sha256 arm64_golden_gate: "3bef0c1c734fffb6f68acf4fc73afe788b144a25bbc05d03de4d702cea75860f"
    sha256 arm64_tahoe:       "cc898f4352542e272fc41dec4bb3d7a7be389c12f481b9b7c3a1ba73da53cc62"
    sha256 arm64_sequoia:     "70772f46082d2a508f5775820d0dfb077e5d586dd09595397341a1693af79fdd"
    sha256 arm64_linux:       "4bf26c2996edde8b7f52472a0d3435081fa732466b6f75877e5b0e2d6d7b2427"
    sha256 x86_64_linux:      "013ff824dbd354cb6a3a69f5391c0d6bb2fbf32b457b1105df6e122097c3aebf"
  end

  depends_on "bison" => :build # macOS bison is too old
  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "libxml2"
  depends_on "lz4"
  depends_on "openssl@4"
  depends_on "pcre2"
  depends_on "readline" # Compilation fails with libedit
  depends_on "xz"

  uses_from_macos "python" => :build
  uses_from_macos "bzip2"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    args = %w[
      -DRELEASE_VERSION=ON
      -DASSERT=OFF
      -DSTRICT=OFF
      -DTESTING=OFF
      -DFITS=OFF
      -DGEOM=OFF
      -DNETCDF=OFF
      -DODBC=OFF
      -DPY3INTEGRATION=OFF
      -DRINTEGRATION=OFF
      -DSHP=OFF
      -DWITH_BZ2=ON
      -DWITH_CMOCKA=OFF
      -DWITH_CURL=ON
      -DWITH_LZ4=ON
      -DWITH_LZMA=ON
      -DWITH_OPENSSL=ON
      -DWITH_PCRE=ON
      -DWITH_PROJ=OFF
      -DWITH_RTREE=OFF
      -DWITH_SQLPARSE=OFF
      -DWITH_VALGRIND=OFF
      -DWITH_XML2=ON
      -DWITH_ZLIB=ON
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    # remove reference to shims directory from compilation/linking info
    inreplace "build/tools/mserver/monet_version.c", %r{"/[^ ]*/}, "\""
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    # assert_match "Usage", shell_output("#{bin}/mclient --help 2>&1")
    system bin/"monetdbd", "create", testpath/"dbfarm"
    assert_path_exists testpath/"dbfarm"
  end
end
