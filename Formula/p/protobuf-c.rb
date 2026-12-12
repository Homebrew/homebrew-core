class ProtobufC < Formula
  desc "Protocol buffers library"
  homepage "https://github.com/protobuf-c/protobuf-c"
  url "https://github.com/protobuf-c/protobuf-c/releases/download/v1.5.2/protobuf-c-1.5.2.tar.gz"
  sha256 "e2c86271873a79c92b58fef7ebf8de1aa0df4738347a8bd5d4e65a80a16d0d24"
  license "BSD-2-Clause"
  revision 21
  compatibility_version 1

  bottle do
    manifest_sha256 "829f62adbb1f7729435e9cc6cae8cb6e04e0ea5cb96ea7e0f24b2982088eb84e"
    sha256 cellar: :any, arm64_golden_gate: "bafb38ba415518ca491eda5068bc7d6387f6f9d03a1e32b3a363249b9dcaf9f9"
    sha256 cellar: :any, arm64_tahoe:       "783d2de6a8200a1d752411959bae644cdbef807b53b0fee811a769d86e8e93ba"
    sha256 cellar: :any, arm64_sequoia:     "5bcbd8203cfd82b4c83f9d6eb103979702c9cada544e431e364a6ccd76e21756"
    sha256               arm64_linux:       "cc05d68ed1dc43967fafb950e07774df3aeb20e08abe60cae2d16701dfa76f72"
    sha256               x86_64_linux:      "14922b2e828e0305bb64504b7ff291a5ba88301361fed73c054a69e157dc7732"
  end

  head do
    url "https://github.com/protobuf-c/protobuf-c.git", branch: "master"

    depends_on "asciidoc" => :build
    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  depends_on "pkgconf" => :build
  depends_on "abseil"
  depends_on "protobuf"

  # Apply commit from open PR to support Protobuf 34
  patch do
    url "https://github.com/protobuf-c/protobuf-c/commit/d39f001b4578966600de0aaf7fc665eec6e057e5.patch?full_index=1"
    sha256 "10b5ea9c08f62be10ceb1df24a3211118a94cb0d09efcdf043ac3542368915fb"
    type :unofficial
    resolves "https://github.com/protobuf-c/protobuf-c/pull/797"
  end

  deny_network_access!

  def install
    system "autoreconf", "--force", "--install", "--verbose" if build.head?
    system "./configure", *std_configure_args
    system "make", "install"
  end

  test do
    testdata = <<~PROTO
      syntax = "proto3";
      package test;
      message TestCase {
        string name = 4;
      }
      message Test {
        repeated TestCase case = 1;
      }
    PROTO
    (testpath/"test.proto").write testdata
    system formula_opt_bin("protobuf")/"protoc", "test.proto", "--c_out=."

    testpath.glob("test.pb-c.*").map(&:unlink)
    system bin/"protoc-c", "test.proto", "--c_out=."
  end
end
