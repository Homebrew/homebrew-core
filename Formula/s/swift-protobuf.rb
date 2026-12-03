class SwiftProtobuf < Formula
  desc "Plugin and runtime library for using protobuf with Swift"
  homepage "https://github.com/apple/swift-protobuf"
  # We use a git checkout as swift needs to find submodule files specified
  # in Package.swift even though they aren't built for `protoc-gen-swift`
  url "https://github.com/apple/swift-protobuf.git",
      tag:      "1.42.1",
      revision: "e4042831ebb4b6774a88d8c7fa75df6e1b25cd1b"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/apple/swift-protobuf.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "594012b1b19f7cc2890fc6ab16eb0af3c2f837d3dcd2fef204522d1a1815ac06"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "450adbbc6e49d1397abe70d39e653b892929ac1e465515b388b9d60730e4ab50"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "efdec143943dafd49572109841046bd05cc7ce7955c14c4f6eee18663d672e52"
    sha256 cellar: :any,                 arm64_sequoia:     "4120f333d3bd0056489e08c4050e0d24ff8907c79d3c7efdde39639ef684059d"
    sha256 cellar: :any,                 arm64_linux:       "6bff44cfc9fe2aba99bfc79416543a5b39f085ed59d54294773bedbb12e9fabe"
    sha256 cellar: :any,                 x86_64_linux:      "01464c6e314fbcdec1bf51850ccb8281368d626009c227f56f2e392ef413ce53"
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
