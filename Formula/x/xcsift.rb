class Xcsift < Formula
  desc "Swift tool to parse xcodebuild output for coding agents"
  homepage "https://ldomaradzki.github.io/xcsift/"
  url "https://github.com/ldomaradzki/xcsift/archive/refs/tags/v1.7.7.tar.gz"
  sha256 "c16b65f5d0436f59e0e8f4689c0b4ab57a6aa67b041f9a55eae0b97817e4a2e3"
  license "MIT"
  head "https://github.com/ldomaradzki/xcsift.git", branch: "master"

  bottle do
    manifest_sha256 "e2e6722316d02dac46b879f3e465d4ce17172df9a959e10b42d8bffc25c3021e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7ffebba80dab6da45021be48e72c6e43e55bb6a99031735f9a9b8627de503dd4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8dfddbc11401b98b84e906ed2a2bfdcf0335e28e89e70cbae86b0889db6935e5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f7476ccc96cecb95312966cb247009c3e019bf7711093826bda0fbcc68eb21b3"
    sha256 cellar: :any,                 arm64_linux:       "c1b1e87f89acf22a24c8185b14965c4860df9cb502b4690e71f104043d3a9cc6"
    sha256 cellar: :any,                 x86_64_linux:      "5a4dea931f6dda4070a3f7b57fe5e4bdbafe30ab82171b31163c9dd6285b3eef"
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
