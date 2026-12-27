class SwiftSection < Formula
  desc "CLI tool for parsing mach-o files to obtain Swift information"
  homepage "https://github.com/MxIris-Reverse-Engineering/MachOSwiftSection"
  url "https://github.com/MxIris-Reverse-Engineering/MachOSwiftSection/archive/refs/tags/0.30.0.tar.gz"
  sha256 "b967d4b90dea3d045c9d44bcc4f407713a8098c6a1a1e7d96352d9ad86b3e9ad"
  license "MIT"
  head "https://github.com/MxIris-Reverse-Engineering/MachOSwiftSection.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "dc5dbd52ad3b676ad6c2b3cb52612a26fd20bc856eab7f255d58a6e056b2fc67"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "84e4a27bac1714cb1f12bf64d1f0c0f0f29d906de66efdd04e9344974a203403"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a22fce6dcd2a1cfebba537638c5b0ba3b8ea29995f9a6dca988b27db5b9e9930"
  end

  # The Package.swift file requires Swift 6.2 or later.
  # But it is failed to build on Sequoia with Xcode 26.3
  depends_on xcode: ["26.4", :build]
  depends_on macos: :tahoe # aligned to build Xcode as cannot cross-compile

  uses_from_macos "swift" => :build

  deny_network_access!

  def fetch
    system "swift", "package", "resolve", "--disable-sandbox"
  end

  def install
    # Swift Build bypasses our compiler and linker shims, so use the native build system.
    system "swift", "build", "--build-system", "native", "--product", "swift-section", *std_swift_args
    bin.install ".build/release/swift-section"
    generate_completions_from_executable(bin/"swift-section", "--generate-completion-script")
  end

  test do
    (testpath/"test.swift").write <<~SWIFT
      public struct MyTestStruct {
          public let id: Int
          public let name: String
          public init(id: Int, name: String) {
              self.id = id
              self.name = name
          }
      }
    SWIFT

    system "swiftc", "-emit-library", "-module-name", "Test", "Test.swift", "-o", "libTest.dylib"
    system bin/"swift-section", "dump", "libTest.dylib", "-o", "output.txt", "-s", "types"
    assert_match "MyTestStruct", (testpath/"output.txt").read
  end
end
