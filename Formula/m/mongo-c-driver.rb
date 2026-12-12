class MongoCDriver < Formula
  desc "C driver for MongoDB"
  homepage "https://github.com/mongodb/mongo-c-driver"
  url "https://github.com/mongodb/mongo-c-driver/archive/refs/tags/2.6.1.tar.gz"
  sha256 "d92d89cd602d3cc1450a9a62c00f4018566c56505d0095974c1a9a81c832a2bf"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/mongodb/mongo-c-driver.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "2042de3dfae03ef54c7967c937a9c49a9e5a95e261832fa29307482defcf3719"
    sha256 cellar: :any, arm64_golden_gate: "f3e2893a797da3395a9b5dd1c32b1b93b782c89c657caec5915db5d2b985f151"
    sha256 cellar: :any, arm64_tahoe:       "8f49aa684ad882881cd8b72dcb0bc8c091bdab3af66978096ca331c601b0e739"
    sha256 cellar: :any, arm64_sequoia:     "454f2ec3d7d458231d2aab5a5393bfc1cc5598f91b005ea5df221959bd05c908"
    sha256 cellar: :any, arm64_linux:       "6f03c38ea1d1151b902bac7b75962775554ea6a2ecb7c85db192a26acf15af00"
    sha256 cellar: :any, x86_64_linux:      "eb007840147568373d4594434b00aebfcd42d27c36999019ad9581eb53892677"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "sphinx-doc" => :build
  depends_on "openssl@4"
  depends_on "zstd"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    File.write "VERSION_CURRENT", version.to_s if build.stable?
    inreplace "src/libmongoc/src/mongoc/mongoc-config.h.in", "@MONGOC_CC@", ENV.cc

    system "cmake", "-S", ".", "-B", "build", "-DCMAKE_INSTALL_RPATH=#{rpath}", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    (pkgshare/"libbson").install "src/libbson/examples"
    (pkgshare/"libmongoc").install "src/libmongoc/examples"
  end

  test do
    system ENV.cc, "-o", "test", pkgshare/"libbson/examples/json-to-bson.c",
      "-I#{include}/bson-#{version.major_minor_patch}", "-L#{lib}", "-lbson2"
    (testpath/"test.json").write('{"name": "test"}')
    assert_match "\u0000test\u0000", shell_output("./test test.json")

    system ENV.cc, "-o", "test", pkgshare/"libmongoc/examples/mongoc-ping.c",
      "-I#{include}/mongoc-#{version.major_minor_patch}", "-I#{include}/bson-#{version.major_minor_patch}",
      "-L#{lib}", "-lmongoc2", "-lbson2"
    assert_match "No suitable servers", shell_output("./test mongodb://0.0.0.0 2>&1", 3)
  end
end
