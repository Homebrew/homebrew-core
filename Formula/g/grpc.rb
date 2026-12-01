class Grpc < Formula
  desc "Next generation open source RPC library and framework"
  homepage "https://grpc.io/"
  license "Apache-2.0"
  revision 1
  compatibility_version 8
  head "https://github.com/grpc/grpc.git", branch: "master"

  stable do
    url "https://github.com/grpc/grpc/archive/refs/tags/v1.86.0.tar.gz"
    sha256 "03d350c8823a82a01612032a564a98d98bf20755d66dbc23107a853c5517cf32"

    resource "grpc-proto" do
      url "https://github.com/grpc/grpc-proto/archive/dd549fc4ed04b60b0fdd3866b82ef0a7c87c6e4f.tar.gz"
      version "dd549fc4ed04b60b0fdd3866b82ef0a7c87c6e4f"
      sha256 "6aaa807572edfe307eaddc15161ce684d02d054e3fca36b38993efc85575ddfa"

      livecheck do
        url "https://api.github.com/repos/grpc/grpc/contents/third_party/grpc-proto?ref=v#{LATEST_VERSION}"
        strategy :json do |json|
          json["sha"]
        end
      end
    end
  end

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check releases instead of the Git
  # tags. Upstream maintains multiple major/minor versions and the "latest"
  # release may be for an older version, so we have to check multiple releases
  # to identify the highest version.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_releases
  end

  bottle do
    manifest_sha256 "b77b7c843913c6cd94c02debac9c3bda492e2a199b2a1a1497066b32b0a09a20"
    sha256 cellar: :any, arm64_golden_gate: "58f56d42f4771523e3a3be38b91a26493c93a765ca07fac4baaeaad90ade773c"
    sha256 cellar: :any, arm64_tahoe:       "99b01bb228befd6206a54816dda6f44df2aa5e025b2a5f15657a3c5fed82aab0"
    sha256 cellar: :any, arm64_sequoia:     "0369d4043ffc3e58fe6e596649c10063dd8564376c5d0c2bea8f0faf423e4f18"
    sha256               arm64_linux:       "e6aeecbe4904c099b9591d71b274f8693e348d114ade55a6b19a84b373128116"
    sha256               x86_64_linux:      "219924a0b210397f0c370f9d84ad95db0fd5ea7e2aad72efbcc9628e38a1d400"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :test
  depends_on "abseil"
  depends_on "c-ares"
  depends_on "openssl@4"
  depends_on "protobuf"
  depends_on "re2"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # Fix build with OpenSSL 4
  patch do
    url "https://github.com/grpc/grpc/commit/a4ce13edd2440357ed5e2bb1b01a8101252564eb.patch?full_index=1"
    sha256 "bb69e2e95121e1c1fde93049b647ef4b0f1a1c813606deb10f615d425d5f0c45"
    type :unofficial
    resolves "https://github.com/grpc/grpc/issues/44051"
  end

  # Fix build with monolithic shared Abseil
  patch do
    url "https://github.com/grpc/grpc/commit/709b34d884b902da7dd81e4a250b6ef9adac8652.patch?full_index=1"
    sha256 "9688d41b24326af424292db2ed9aa8e489027bede6ee68288a7e0abb33c460f0"
    type :unofficial
    resolves "https://github.com/grpc/grpc/pull/44069"
  end

  deny_network_access!

  def install
    resource("grpc-proto").stage("third_party/grpc-proto") if build.stable?

    args = %W[
      -DCMAKE_CXX_STANDARD=17
      -DCMAKE_INSTALL_RPATH=#{rpath}
      -DBUILD_SHARED_LIBS=ON
      -DgRPC_INSTALL=ON
      -DgRPC_BUILD_TESTS=OFF
      -DgRPC_ABSL_PROVIDER=package
      -DgRPC_CARES_PROVIDER=package
      -DgRPC_PROTOBUF_PROVIDER=package
      -DgRPC_SSL_PROVIDER=package
      -DgRPC_ZLIB_PROVIDER=package
      -DgRPC_RE2_PROVIDER=package
    ]
    system "cmake", "-S", ".", "-B", "_build", *args, *std_cmake_args
    system "cmake", "--build", "_build"
    system "cmake", "--install", "_build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <grpc/grpc.h>
      int main() {
        grpc_init();
        grpc_shutdown();
        return GRPC_STATUS_OK;
      }
    CPP

    ENV.prepend_path "PKG_CONFIG_PATH", formula_opt_lib("zlib-ng-compat")/"pkgconfig" if OS.linux?
    flags = shell_output("pkgconf --cflags --libs libcares protobuf re2 grpc++").chomp.split
    system ENV.cc, "test.cpp", "-L#{formula_opt_lib("abseil")}", *flags, "-o", "test"
    system "./test"
  end
end
