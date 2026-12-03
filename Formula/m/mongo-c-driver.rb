class MongoCDriver < Formula
  desc "C driver for MongoDB"
  homepage "https://github.com/mongodb/mongo-c-driver"
  url "https://github.com/mongodb/mongo-c-driver/archive/refs/tags/2.6.0.tar.gz"
  sha256 "2acc123e1924ecdb32c2b9360a470094d16a78394aea79911a0e1136b0637407"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/mongodb/mongo-c-driver.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "d711d76738dac31d4323acd30d8e3b4bae60fdf64b7510dc7079efd307b8ccb5"
    sha256 cellar: :any, arm64_golden_gate: "2ba12a9ed0ba0b8c73f2deeb7e1f85b6e8cd3ae43acf0a7976f00c6351c38701"
    sha256 cellar: :any, arm64_tahoe:       "ae62e3c7683a461d75d58aaced60e4c009ff7142a5e6352324787de1867caf65"
    sha256 cellar: :any, arm64_sequoia:     "9cd854d4638488af20ab1ba7a41d49328b9f1362e0d34c7c0652ebcc00c62a95"
    sha256 cellar: :any, arm64_linux:       "93ab2d18e38d4640a7c69e1878a9391640256c2dc4087e710a46e095bab899b4"
    sha256 cellar: :any, x86_64_linux:      "f425c281df8825d8472f27eb27d4e22992354078a18bdef19c794f4e072a9cee"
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
