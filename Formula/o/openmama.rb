class Openmama < Formula
  desc "Open source high performance messaging API for various Market Data sources"
  homepage "https://openmama.finos.org"
  url "https://github.com/finos/OpenMAMA/archive/refs/tags/OpenMAMA-6.3.2-release.tar.gz"
  sha256 "5c09b5c73467c4122fe275c0f880c70e4b9f6f8d1ecbaa1aeeac7d8195d9ffef"
  license "LGPL-2.1-only"

  livecheck do
    url :stable
    regex(/^OpenMAMA[._-]v?(\d+(?:\.\d+)+)(?:-release)?$/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "cf282ef35ca823a661bb170285a7c0cbc87e73e9c14742e324e10c061486e0c2"
    sha256 cellar: :any, arm64_golden_gate: "d2dba1a51b687d8b44c4b0cbc20f1a3d59014cb595135011e16c5f9bbca797a9"
    sha256 cellar: :any, arm64_tahoe:       "89393ac4886d54db020fde4528a946d3e6e7dcbf8eed839c161a92239450f50e"
    sha256 cellar: :any, arm64_sequoia:     "1eabb509c7da32f5b658fdfb158a6fb7ca4dcdc4a53df1468813bb59fc019ffd"
    sha256 cellar: :any, arm64_linux:       "50afa6b07175d971e5c81f7206d1c3bbf2786dc4b6b4ad423a91f51130d2c222"
    sha256 cellar: :any, x86_64_linux:      "4339391f03a065035fee2d1dccabafa60290cc79f3aa9f9c309ca4e467039450"
  end

  depends_on "cmake" => :build
  depends_on "apr"
  depends_on "apr-util"
  depends_on "libevent"
  depends_on "qpid-proton"

  uses_from_macos "flex" => :build
  uses_from_macos "ncurses"

  on_linux do
    depends_on "libuuid"
  end

  deny_network_access!

  def install
    args = %W[
      -DAPR_ROOT=#{formula_opt_prefix("apr")}
      -DAPRUTIL_ROOT=#{formula_opt_prefix("apr-util")}
      -DPROTON_ROOT=#{formula_opt_prefix("qpid-proton")}
      -DCMAKE_INSTALL_RPATH=#{rpath}
      -DINSTALL_RUNTIME_DEPENDENCIES=OFF
      -DWITH_TESTTOOLS=OFF
      -DOPENMAMA_VERSION=#{version}
    ]
    if OS.mac?
      sdk_path = MacOS.sdk_for_formula(self).path
      args += %W[-DUUID_INCLUDE_DIRS=#{sdk_path}/usr/include -DUUID_LIBRARIES=c]
    end

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    system bin/"mamalistenc", "-?"

    (testpath/"test.c").write <<~C
      #include <mama/mama.h>
      #include <stdio.h>
      int main() {
          mamaBridge bridge;
          fclose(stderr);
          mama_status status = mama_loadBridge(&bridge, "qpid");
          if (status != MAMA_STATUS_OK) return 1;
          const char* version = mama_getVersion(bridge);
          if (NULL == version) return 2;
          printf("%s\\n", version);
          return 0;
      }
    C

    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-lmama", "-o", "test"
    assert_includes shell_output("./test"), version.to_s
  end
end
