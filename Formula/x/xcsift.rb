class Xcsift < Formula
  desc "Swift tool to parse xcodebuild output for coding agents"
  homepage "https://ldomaradzki.github.io/xcsift/"
  url "https://github.com/ldomaradzki/xcsift/archive/refs/tags/v1.7.7.tar.gz"
  sha256 "c16b65f5d0436f59e0e8f4689c0b4ab57a6aa67b041f9a55eae0b97817e4a2e3"
  license "MIT"
  head "https://github.com/ldomaradzki/xcsift.git", branch: "master"

  bottle do
    manifest_sha256 "9774a95f499908dd7896f94dff39849eb73006355ec564fc5a94fb0a8639958f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4ea42ee01dbd9c556b594e86c4fffd995c22a7ec8879d2dc65a8193dd0736f73"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ea6b62995a0a70425700a57e0d3f5837e61737f94877550db909fb1eda92aa7a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a90e30e6b80e187f1fba349c2c3da79145bd4d37e2b556b4927d13e8fc5a5da3"
    sha256 cellar: :any,                 arm64_linux:       "4700cbfe6ab50dbfd425548b1cbd28192d096bac21f6f4eb95ebd5313c178878"
    sha256 cellar: :any,                 x86_64_linux:      "65d072e42ba9e42c7dc1327ea9d0dd80ab9d5c644576cf60e69932a65994c88b"
  end

  uses_from_macos "swift" => :build, since: :sonoma

  on_macos do
    depends_on xcode: ["16.0", :build]
  end

  deny_network_access!

  def fetch
    system "swift", "package", "resolve", "--disable-sandbox"
  end

  def install
    inreplace "Sources/xcsift/main.swift", "VERSION_PLACEHOLDER", version.to_s

    # Swift Build bypasses our compiler and linker shims, so use the native build system.
    args = %w[--build-system native]
    args += %w[--static-swift-stdlib -Xswiftc -use-ld=ld] if OS.linux?

    system "swift", "build", *args, *std_swift_args
    bin.install ".build/release/xcsift"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/xcsift --version")

    output = pipe_output(bin/"xcsift", "Build succeeded")
    assert_match "status", output
    assert_match "summary", output
  end
end
