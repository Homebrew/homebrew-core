class AwsCMqtt < Formula
  desc "C99 implementation of the MQTT 3.1.1 specification"
  homepage "https://github.com/awslabs/aws-c-mqtt"
  url "https://github.com/awslabs/aws-c-mqtt/archive/refs/tags/v1.1.5.tar.gz"
  sha256 "b96c6bfb7a6b128f1863165d741b3540bc3fbabbfebd22cf228d93a6ca3c351b"
  license "Apache-2.0"
  compatibility_version 4

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "ba9c24bb1d520802ea149a40e2bf5fda4eca3f8f94bc0db16a297423d558d648"
    sha256 cellar: :any, arm64_golden_gate: "71613dc2725f7614c215ffd46ea3441e788f5a2ac72e3ebc816859ff4c64d738"
    sha256 cellar: :any, arm64_tahoe:       "a5913fccaf7a7a2f654fd5791481c6ca60341b81ad026f253ca94ee8798f5d63"
    sha256 cellar: :any, arm64_sequoia:     "0ae7dfd15bc6a42825da6643d8fa6b91979239ae7e466ec6774f50ef1ddf7af3"
    sha256 cellar: :any, arm64_linux:       "a841f4df3c14b7d07979157eaf0f3172d6c1d1644c1c91c68a1ad419d7898eeb"
    sha256 cellar: :any, x86_64_linux:      "c766fa6983c4beb604cd95b726a4aa67a9a87379295101a552bad24d25082627"
  end

  depends_on "cmake" => :build
  depends_on "aws-c-common"
  depends_on "aws-c-http"
  depends_on "aws-c-io"

  deny_network_access!

  def install
    args = ["-DBUILD_SHARED_LIBS=ON"]
    # Avoid linkage to `aws-c-cal` and `aws-c-compression`
    args << "-DCMAKE_SHARED_LINKER_FLAGS=-Wl,-dead_strip_dylibs" if OS.mac?

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <aws/common/allocator.h>
      #include <aws/mqtt/mqtt.h>

      int main(void) {
        struct aws_allocator *allocator = aws_default_allocator();
        aws_mqtt_library_init(allocator);
        aws_mqtt_library_clean_up();
        return 0;
      }
    C
    system ENV.cc, "test.c", "-o", "test", "-L#{lib}", "-laws-c-mqtt",
                   "-L#{formula_opt_lib("aws-c-common")}", "-laws-c-common"
    system "./test"
  end
end
