class LibtorrentRasterbar < Formula
  desc "C++ bittorrent library with Python bindings"
  homepage "https://www.libtorrent.org/"
  url "https://github.com/arvidn/libtorrent/releases/download/v2.1.3/libtorrent-rasterbar-2.1.3.tar.gz"
  sha256 "de05681acc564651211b4351af7d633a7a225587f0604611d657729dec299ae6"
  license "BSD-3-Clause"
  revision 1
  compatibility_version 1
  head "https://github.com/arvidn/libtorrent.git", branch: "RC_2_1"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:[._]\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "17c878c774b65e63c83478d5cbd0f095683578045c4e621b6458ea2c115b9740"
    sha256 cellar: :any, arm64_golden_gate: "e32cd418933a0e6d7516950e9924102a8ab7fcee08459e3bfbb74f41f1d928bd"
    sha256 cellar: :any, arm64_tahoe:       "cfed1ae28986e2cb8ea6fe01e3f78731fc48a48ac59460a0f663c2a5107cfaac"
    sha256 cellar: :any, arm64_sequoia:     "64359c1567d0c596398a375a3377cd05fb003a6c5a41c10d93ef58e02e557873"
    sha256 cellar: :any, arm64_linux:       "49b68d20b0c9422c9d6fdc61f77dc98883aa82b93d1a564a7ee3de3ebcd16058"
    sha256 cellar: :any, x86_64_linux:      "934fd1bb78d8fb8c6e31ff3d8c9f15e19f47dd85e27e2113d3cddd1fc67dba6e"
  end

  depends_on "cmake" => :build
  depends_on "python-setuptools" => :build
  depends_on "boost"
  depends_on "boost-python3"
  depends_on "openssl@4"
  depends_on "python@3.15"

  conflicts_with "libtorrent-rakshasa", because: "both use the same libname"

  # Apply Arch Linux patch to build with Boost 1.93.0
  # TODO: check on https://github.com/boostorg/json/issues/1233
  patch do
    url "https://gitlab.archlinux.org/archlinux/packaging/packages/libtorrent-rasterbar/-/raw/0ff1a020f4dea73ddaba02680a4e9013b4c4241e/boost-1.93.patch"
    sha256 "9f7481c33fbefb7ad922292e8796bbf035f522c83fe22f1d785105e8bab0ea76"
    type :unofficial
    resolves "https://github.com/arvidn/libtorrent/issues/9340"
  end

  deny_network_access!

  def install
    # Work around Homebrew's prefix scheme, which makes Python's reported
    # site-packages path absolute and outside the keg.
    site_packages = prefix/Language::Python.site_packages(python3)
    inreplace "bindings/python/CMakeLists.txt", "${_PYTHON3_SITE_ARCH}", site_packages

    args = %W[
      -DCMAKE_CXX_STANDARD=17
      -Dencryption=ON
      -Dpython-bindings=ON
      -Dpython-egg-info=ON
      -DCMAKE_INSTALL_RPATH=#{lib}
      -DNO_EXAMPLES=ON
      -DNO_TESTS=ON
    ]

    system "cmake", "-S", ".", "-B", "build", *std_cmake_args, *args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    libexec.install "examples"
  end

  test do
    args = [
      "-I#{formula_opt_include("boost")}",
      "-L#{formula_opt_lib("boost")}",
      "-I#{include}",
      "-L#{lib}",
      "-DTORRENT_USE_OPENSSL",
      "-lpthread",
      "-ltorrent-rasterbar",
    ]

    if OS.mac?
      args += [
        "-framework",
        "SystemConfiguration",
        "-framework",
        "CoreFoundation",
      ]
    end

    system ENV.cxx, libexec/"examples/make_torrent.cpp",
                    "-std=c++17", *args, "-o", "test"
    system "./test", test_fixtures("test.mp3"), "-o", "test.torrent"
    assert_path_exists testpath/"test.torrent"

    system python3, "-c", "import libtorrent"
  end
end
