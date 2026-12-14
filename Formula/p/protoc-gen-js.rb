class ProtocGenJs < Formula
  desc "Protocol buffers JavaScript generator plugin"
  homepage "https://github.com/protocolbuffers/protobuf-javascript"
  url "https://github.com/protocolbuffers/protobuf-javascript/archive/refs/tags/v4.0.3.tar.gz"
  sha256 "43ea40481e7b5efdeccf4a0926226b0bd4f61386cdb819a55ce55f5828e32025"
  license "BSD-3-Clause"
  revision 2
  compatibility_version 1
  head "https://github.com/protocolbuffers/protobuf-javascript.git", branch: "main"

  bottle do
    manifest_sha256 "467584622d9a283e4e3eef3b7a6eb48469f3969d12dceab61fa030e2f778e511"
    sha256 cellar: :any, arm64_golden_gate: "7454f1280907547048f974f6a71b3c497f9480f564012f48128e7af7416692b8"
    sha256 cellar: :any, arm64_tahoe:       "68fac4ec7da920e898f98c874924011406c3fef1e6d0cae6157b79dc1a93d7de"
    sha256 cellar: :any, arm64_sequoia:     "d34eac1b788b1e2e33625bdb9ec6ee5b21d222bc132c17eb20b2b38df73882e8"
    sha256 cellar: :any, arm64_linux:       "575a61b88d402d656e017ae2acd6dbb315f2fbd2d98ed379b3b01d8df3885246"
    sha256 cellar: :any, x86_64_linux:      "82c083050e4d2a0cf88564124884a8d4419607c5946d2b974c9578e9c3454003"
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
