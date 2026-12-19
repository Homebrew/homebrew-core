class SwiftProtobuf < Formula
  desc "Plugin and runtime library for using protobuf with Swift"
  homepage "https://github.com/apple/swift-protobuf"
  # We use a git checkout as swift needs to find submodule files specified
  # in Package.swift even though they aren't built for `protoc-gen-swift`
  url "https://github.com/apple/swift-protobuf.git",
      tag:      "1.44.0",
      revision: "d872f9c7082449ce9319f7c427afc411422be4de"
  license "Apache-2.0"
  revision 1
  compatibility_version 1
  head "https://github.com/apple/swift-protobuf.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "252058ac0ba63ad0d82ee6e9093af573312e237029bda14d347fdb113e508fea"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bf313c912939f55e08fcfde1e5e5fce612fc6ccda8446b583096a08c87c80aa7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "20ce3ee74126ed2c182bc1afe4437ed4e05e6c6a86854dfd61b4460b6189b289"
    sha256 cellar: :any,                 arm64_sequoia:     "563bf5ca2d14daf4f793c84990c1717f12980ace39e62307fd234252f409b6a1"
    sha256 cellar: :any,                 arm64_linux:       "e8e86f0da060d24a879ba2d7cc006def0750219e8626d01916cd12e0205390d5"
    sha256 cellar: :any,                 x86_64_linux:      "699ccecaf340e718b38b629e6e123c38afb1027a47ad7dccff6b716cbeb555fd"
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
