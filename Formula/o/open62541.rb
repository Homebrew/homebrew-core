class Open62541 < Formula
  desc "Open source implementation of OPC UA"
  homepage "https://open62541.org/"
  url "https://github.com/open62541/open62541/archive/refs/tags/v1.5.11.tar.gz"
  sha256 "b7832a15e941e70f8e48475c2c6fbcaf8d82ff888822f7fce73177f3ad721f7d"
  license "MPL-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "cab4061a9efe70c3d1840f9c2b74e1b4c10708e98efdd2cf3e08e07e1d22beca"
    sha256 cellar: :any, arm64_golden_gate: "0a861e599627bb09a7954fcbe43b58a5856a694889777b3412c638a6b0682d5b"
    sha256 cellar: :any, arm64_tahoe:       "567d5e0551640841cdf6398b06a5a22362052dbe2952eae945244c75d266be83"
    sha256 cellar: :any, arm64_sequoia:     "e823a1a53975d4372961cd851285dee8c61b734f5674c767e993e94f195d773a"
    sha256 cellar: :any, arm64_linux:       "be086557df3de9612a0dc23d3afe7285ea44b2710ddc15ca9bf1de38f8c24bcf"
    sha256 cellar: :any, x86_64_linux:      "f882f38e67185bfbba37dacff894365c7ae1cefd79ffc20ee84e5755a0c51980"
  end

  depends_on "cmake" => :build
  uses_from_macos "python" => :build

  deny_network_access!

  def install
    cmake_args = %w[
      -DBUILD_SHARED_LIBS=ON
      -DUA_ENABLE_DISCOVERY=ON
      -DUA_ENABLE_HISTORIZING=ON
      -DUA_ENABLE_JSON_ENCODING=ON
    ]
    system "cmake", "-S", ".", "-B", "build", *cmake_args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <open62541/client_config_default.h>
      #include <assert.h>

      int main(void) {
        UA_Client *client = UA_Client_new();
        assert(client != NULL);
        return 0;
      }
    C
    system ENV.cc, "./test.c", "-o", "test", "-I#{include}", "-L#{lib}", "-lopen62541"
    system "./test"
  end
end
