class SwiftProtobuf < Formula
  desc "Plugin and runtime library for using protobuf with Swift"
  homepage "https://github.com/apple/swift-protobuf"
  # We use a git checkout as swift needs to find submodule files specified
  # in Package.swift even though they aren't built for `protoc-gen-swift`
  url "https://github.com/apple/swift-protobuf.git",
      tag:      "1.42.0",
      revision: "02f9a1afe8a890b6ce0f434dea6f1316c1475da8"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/apple/swift-protobuf.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "7e681a4534a404f613e8c50c800ad46cd0dbff9554a74a8c5ee9bd9166d35465"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d53a53b8a681bf3a2e83480852f51fd12bb928f642baec1a5177b11517694316"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e01461cf10ae405fe9b8f8c71ee82470c2e45e33c5df5699601c06b455850b26"
    sha256 cellar: :any,                 arm64_sequoia:     "28f19798614e893f002c0f28ee3f1d29caf7d3d54336a1a3137d2ab85cdc4957"
    sha256 cellar: :any,                 arm64_linux:       "1339b1d1ace27970cc8e366b98af2a346d1f5f842d2764406ab8ddf74fec6a87"
    sha256 cellar: :any,                 x86_64_linux:      "83c1426eea28739406eb5f114217f76b71f9c23401d4ee79d0cd4522a9449291"
  end

  depends_on "protobuf"

  uses_from_macos "swift" => :build, since: :tahoe # swift 6.2+

  on_macos do
    depends_on xcode: ["15.3", :build]
  end

  deny_network_access!

  def fetch
    # SwiftPM tries to apply its own sandbox, which cannot nest inside the
    # build sandbox; Homebrew's sandbox still confines the whole process.
    system "swift", "package", "resolve", "--disable-sandbox"
  end

  def install
    system "swift", "build", "--product", "protoc-gen-swift", *std_swift_args
    bin.install ".build/release/protoc-gen-swift"
    doc.install "Documentation/PLUGIN.md"
  end

  test do
    (testpath/"test.proto").write <<~PROTO
      syntax = "proto3";
      enum Flavor {
        CHOCOLATE = 0;
        VANILLA = 1;
      }
      message IceCreamCone {
        int32 scoops = 1;
        Flavor flavor = 2;
      }
    PROTO
    system formula_opt_bin("protobuf")/"protoc", "test.proto", "--swift_out=."
    assert_path_exists testpath/"test.pb.swift"
  end
end
