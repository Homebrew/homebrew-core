class ProtocGenJs < Formula
  desc "Protocol buffers JavaScript generator plugin"
  homepage "https://github.com/protocolbuffers/protobuf-javascript"
  url "https://github.com/protocolbuffers/protobuf-javascript/archive/refs/tags/v4.0.3.tar.gz"
  sha256 "43ea40481e7b5efdeccf4a0926226b0bd4f61386cdb819a55ce55f5828e32025"
  license "BSD-3-Clause"
  revision 3
  compatibility_version 1
  head "https://github.com/protocolbuffers/protobuf-javascript.git", branch: "main"

  bottle do
    manifest_sha256 "2c2acf0f51611578d5000a129a7a4ca6c76e2d3ce5ef832a2a908f1eac6d1a86"
    sha256 cellar: :any, arm64_golden_gate: "d027f9f5b90c99e93727818ddc77facfe0ae6794f1a2d3c39e5414135442a2b6"
    sha256 cellar: :any, arm64_tahoe:       "0ee7ef9a4b55991372d4ca80f000df1f48847500d09434fd3da0ce29144ef141"
    sha256 cellar: :any, arm64_sequoia:     "777d20fc4df2f09da14dc3d52b436e83958d0685921028adb2dd65f6a903fea3"
    sha256 cellar: :any, arm64_linux:       "375cbf1eb6f987ca761a0fdcb3ee45e492b1bbb51f0446263ce8f2974184d0cf"
    sha256 cellar: :any, x86_64_linux:      "40ff9f535f0c6c130e36982195a2e2495503f5a77d540775b9f1a469f3e90ecc"
  end

  depends_on "pkgconf" => :build
  depends_on "abseil"
  depends_on "protobuf"

  deny_network_access!

  # We manually build rather than use Bazel as Bazel will build its own copy of Abseil
  # and Protobuf that get statically linked into binary. Check for any upstream changes at
  # https://github.com/protocolbuffers/protobuf-javascript/blob/main/generator/BUILD.bazel
  def install
    system ENV.cxx, "-std=c++17", "generator/generate-version-header.cc", "-o", "generate-version-header"
    system "./generate-version-header", "package.json", "generator/version.h"
    protobuf_flags = Utils.safe_popen_read("pkgconf", "--cflags", "--libs", "protobuf").chomp.split.uniq
    system ENV.cxx, "-std=c++17", "generator/js_generator.cc", "generator/protoc-gen-js.cc",
                    "generator/well_known_types_embed.cc", "-o", "protoc-gen-js", "-I.", *protobuf_flags, "-lprotoc"
    bin.install "protoc-gen-js"
  end

  test do
    (testpath/"person.proto").write <<~PROTO
      syntax = "proto3";

      message Person {
        int64 id = 1;
        string name = 2;
      }
    PROTO
    system formula_opt_bin("protobuf")/"protoc", "--js_out=import_style=commonjs:.", "person.proto"
    assert_path_exists testpath/"person_pb.js"
    refute_predicate (testpath/"person_pb.js").size, :zero?
  end
end
