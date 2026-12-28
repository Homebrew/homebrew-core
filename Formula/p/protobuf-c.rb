class ProtobufC < Formula
  desc "Protocol buffers library"
  homepage "https://github.com/protobuf-c/protobuf-c"
  url "https://github.com/protobuf-c/protobuf-c/releases/download/v1.5.2/protobuf-c-1.5.2.tar.gz"
  sha256 "e2c86271873a79c92b58fef7ebf8de1aa0df4738347a8bd5d4e65a80a16d0d24"
  license "BSD-2-Clause"
  revision 22
  compatibility_version 1

  bottle do
    manifest_sha256 "38bdd754a6b92cb2d839be8a4eaa177290da3123d2c0986f3b3a2dc4e4343f33"
    sha256 cellar: :any, arm64_golden_gate: "298cf8bc6b10c67e297de0f425901471687667793e764f1add9a96e791afc5ae"
    sha256 cellar: :any, arm64_tahoe:       "62b62658ee75a4de6d113dd7e40613225221071643ce438faeb33d6f99237ce3"
    sha256 cellar: :any, arm64_sequoia:     "ceb33ee698cca4932afdd8e499d59b00d48624f7f3120394e83a816cac79a039"
    sha256               arm64_linux:       "6384bb64140f7c175ffb19a0eedcbe8b97c95cf9a2be902bd0bfb02b4d9e33bb"
    sha256               x86_64_linux:      "6659bd77c36288ceaa3259c4a903ef1f647f1960cb6a11f29d32bf0eabc3717a"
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
