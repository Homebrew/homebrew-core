class ProtocGenGrpcJava < Formula
  desc "Protoc plugin for gRPC Java"
  homepage "https://grpc.io/docs/languages/java/"
  url "https://github.com/grpc/grpc-java/archive/refs/tags/v1.86.0.tar.gz"
  sha256 "6bf087bf5bb0dd616d66e8af34b400478d7e770688e0476fee2210d8fda4dc23"
  license "Apache-2.0"
  revision 1

  bottle do
    manifest_sha256 "5d8bcb615958265b53653b519ac6ce727929cbfca40664592e587d4c421b880f"
    sha256 cellar: :any, arm64_golden_gate: "b640b0dc2bedfbb89e505761d8a679636237f713a4a5e82f9e954218fa213d74"
    sha256 cellar: :any, arm64_tahoe:       "59cf8ebdb08aa931ef43755bd851f090ff39a524ef370b52df91dae0786511dc"
    sha256 cellar: :any, arm64_sequoia:     "16ea45f3b1808bd0cc9f03da9a89f94bb4f6742dbd3e139234a1de87c509796d"
    sha256 cellar: :any, arm64_linux:       "255181a0cd41ab1c62ca15b1e0885892dce064518706cb1a39df534321677233"
    sha256 cellar: :any, x86_64_linux:      "3ba59221dea775e21238a707f87d481ea9187cfd62b992de7dfd2ca510050d2b"
  end

  depends_on "gradle@8" => :build
  depends_on "openjdk" => :build
  depends_on "pkgconf" => :build
  depends_on "abseil"
  depends_on "protobuf"

  # Gradle needs to start a localhost server which network sandbox blocks
  allow_network_access! :build

  def install
    # Workaround for newer Protobuf to link to Abseil libraries
    # Ref: https://github.com/grpc/grpc-java/issues/11475
    ENV.append "CXXFLAGS", "-std=c++17"
    ENV.append "CXXFLAGS", Utils.safe_popen_read("pkgconf", "--cflags", "protobuf").chomp
    ENV.append "LDFLAGS", Utils.safe_popen_read("pkgconf", "--libs", "protobuf").chomp

    inreplace "compiler/build.gradle" do |s|
      # Avoid build errors on ARM macOS from old minimum macOS deployment
      s.gsub! '"-mmacosx-version-min=10.7",', ""
      # Avoid static linkage on Linux
      s.gsub! '"-Wl,-Bstatic"', "\"-L#{formula_opt_lib("protobuf")}\""
      s.gsub! ', "-static-libgcc"', ""
    end

    args = %w[--no-daemon --project-dir=compiler -PskipAndroid=true]
    # Show extra logs for failures other than slow Intel macOS
    args += %w[--stacktrace --debug] if !OS.mac? || !Hardware::CPU.intel?

    system "gradle", *args, "java_pluginExecutable"
    bin.install "compiler/build/exe/java_plugin/protoc-gen-grpc-java"

    pkgshare.install "examples/src/main/proto/helloworld.proto"
  end

  test do
    system formula_opt_bin("protobuf")/"protoc", "--grpc-java_out=.", "--proto_path=#{pkgshare}", "helloworld.proto"
    output_file = testpath/"io/grpc/examples/helloworld/GreeterGrpc.java"
    assert_path_exists output_file
    assert_match "public io.grpc.examples.helloworld.HelloReply sayHello(", output_file.read
  end
end
