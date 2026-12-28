class ProtocGenGrpcJava < Formula
  desc "Protoc plugin for gRPC Java"
  homepage "https://grpc.io/docs/languages/java/"
  url "https://github.com/grpc/grpc-java/archive/refs/tags/v1.86.0.tar.gz"
  sha256 "6bf087bf5bb0dd616d66e8af34b400478d7e770688e0476fee2210d8fda4dc23"
  license "Apache-2.0"
  revision 2

  bottle do
    manifest_sha256 "abc38481b79f2a767aa77adf94ba49366e163770458de0671906e86d06403bf4"
    sha256 cellar: :any, arm64_golden_gate: "19e71eaf2f18470f47df278b5cea9a684d44ef9a34843c4a8bd5bd14b7bf0e4c"
    sha256 cellar: :any, arm64_tahoe:       "bccf73ee37b4f8d160140c06a2726df8a59a5e7c8b544069d29a0103c65766ed"
    sha256 cellar: :any, arm64_sequoia:     "b2e46f55f936379ddcd206a48f0b95ac9fca010180009d2f64864d4c109cee3a"
    sha256 cellar: :any, arm64_linux:       "24a156f8135cb9b15d120fe825307446cca80137ee3f3fe1986c03e065a72f47"
    sha256 cellar: :any, x86_64_linux:      "9e67d16be5567865f52351778d215d764d340d0cd7a676169b67022102d2f040"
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
