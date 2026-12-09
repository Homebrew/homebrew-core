class SwiftProtobuf < Formula
  desc "Plugin and runtime library for using protobuf with Swift"
  homepage "https://github.com/apple/swift-protobuf"
  # We use a git checkout as swift needs to find submodule files specified
  # in Package.swift even though they aren't built for `protoc-gen-swift`
  url "https://github.com/apple/swift-protobuf.git",
      tag:      "1.43.0",
      revision: "0c8bd809d31c7322762454fbc2395ce25d1e661f"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/apple/swift-protobuf.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "e898556f54e28178c4b5e68e2b9726fd11875bf0ab65c24557b1537443eb7998"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ac3efc50256dc607b66280f1973418d98d80268b4f196db961ab247a04fc4e62"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6858e1e02c2616d7256f6f083a0f00669fdda93f386fe995b3c82d9174770f2b"
    sha256 cellar: :any,                 arm64_sequoia:     "426845d1c9c2fce1ae501ee0989234f193c42ef06a39aa77c932cc942a0f10d5"
    sha256 cellar: :any,                 arm64_linux:       "b48a8921f37066c7af93fd12531628e641422ec6df05c3d2addaef3331144933"
    sha256 cellar: :any,                 x86_64_linux:      "8204fd83cbba105d30167dfe46ee7b4971fdfb82ba32dc9b0e5bb33ac622d031"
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
