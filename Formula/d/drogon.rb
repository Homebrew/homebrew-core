class Drogon < Formula
  desc "Modern C++ web application framework"
  homepage "https://drogon.org"
  # pull from git tag to get submodules
  url "https://github.com/drogonframework/drogon.git",
      tag:      "v1.9.14",
      revision: "3aae769cc405cf5abb9d477675c6430924f02c7c"
  license "MIT"
  head "https://github.com/drogonframework/drogon.git", branch: "master"

  bottle do
    rebuild 1
    manifest_sha256 "3c7638eb738ac554ce2469df04f2f7e25549ebedb551251c0ac3dad677b603e3"
    sha256 cellar: :any, arm64_golden_gate: "ac33dbe89960150697697e9390f870abe4849fa4862affb6aaf6736efb81f1de"
    sha256 cellar: :any, arm64_tahoe:       "05e4f3016aecc9f38dffe5c1de96c8a744cfd114928b7f025ffac692c9c88b02"
    sha256 cellar: :any, arm64_sequoia:     "dfe0ce261f245242b483a569111b8c78f5d732c0c7dcb255e2b1c10bfdebaff8"
    sha256 cellar: :any, arm64_linux:       "49f8fdebd3982ad6c00d3b5ea34a1d986cc2f9726a992928168cc3de145ad979"
    sha256 cellar: :any, x86_64_linux:      "626c0147da15f0128862091456ff21faee6c5e19fb1895047a185033923399be"
  end

  depends_on "cmake" => [:build, :test]
  depends_on "brotli"
  depends_on "c-ares"
  depends_on "jsoncpp"
  depends_on "openssl@4"

  uses_from_macos "sqlite"

  on_linux do
    depends_on "libuuid"
    depends_on "zlib-ng-compat"
  end

  allow_network_access! :test

  def install
    args = ["-DBUILD_SHARED_LIBS=ON", "-DCMAKE_INSTALL_RPATH=#{rpath}"]
    args << "-DUUID_DIR=#{formula_opt_prefix("libuuid")}" if OS.linux?

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    system bin/"dg_ctl", "create", "project", "hello"
    cd "hello" do
      port = free_port
      inreplace "main.cc", "5555", port.to_s

      openssl_prefix = dep("openssl").opt_prefix
      system "cmake", "-S", ".", "-B", "build", "-DCMAKE_PREFIX_PATH=#{openssl_prefix}"
      system "cmake", "--build", "build"

      with_test_process("build/hello") do
        sleep 1
        result = shell_output("curl -s 127.0.0.1:#{port}")
        assert_match "<hr><center>drogon", result
      end
    end
  end
end
