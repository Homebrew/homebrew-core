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
    manifest_sha256 "db55743450ada345e3fdd8b7d137d500a21117fcc64b6256cd59c32e846bea40"
    sha256 cellar: :any, arm64_golden_gate: "6f0614e00011761b5a3da13e64fe0e1a595bc4e304e205f9ec65f27598df29d8"
    sha256 cellar: :any, arm64_tahoe:       "84c7051ebf4d8e06550f39bc0ebbfdcc806d9e1c7d4687b4ef063e1b71ff216e"
    sha256 cellar: :any, arm64_sequoia:     "4429f5af548ca103986c480822418f60c67659b8228bda5ddc85ac58b820a2e6"
    sha256               arm64_linux:       "7eb5005748db6b47004957a9747d368b8c6da45a69b809721efaff9bbdee7af7"
    sha256               x86_64_linux:      "b20c1e04486d923c8263f39cf9744f23a1b4bf3cb722f49211e093c9a9e0d134"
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
