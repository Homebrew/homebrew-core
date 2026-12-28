class SwiftOutdated < Formula
  desc "Check for outdated Swift package manager dependencies"
  homepage "https://github.com/kiliankoe/swift-outdated"
  url "https://github.com/kiliankoe/swift-outdated/archive/refs/tags/0.15.3.tar.gz"
  sha256 "1f327a5798609707bd2b5a303eb33b4f3d1e0f240e5e27c239be11df1084203b"
  license "MIT"
  head "https://github.com/kiliankoe/swift-outdated.git", branch: "main"

  bottle do
    manifest_sha256 "24e3129b0d8d9c629cbb0fd4b18814a0a2ab539138f77196e24434f98f92c2e2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7f9f7651a92287bc8eebc7dfa513ff3f3f9416e45b5e22e9a5ced9872a4f197a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "19959cded6d835f1dd5a383a838e6f74f6eebb8f36a68cff4ecbb7cc671beba3"
    sha256 cellar: :any,                 arm64_sequoia:     "1a1a83f7efeacb7a082d9d8b95f0850a91813672daaa8079ce9298620e0ca846"
    sha256 cellar: :any,                 arm64_sonoma:      "78b243beec32bf5229a9b749d975b1ed6b5e91726d1eb3a31ddb4200b967b8a9"
    sha256 cellar: :any,                 sonoma:            "611cba1ddd9be942c3e0df02d87f4aceefe6a66cd8b978bdea0bfc3f1fcd0a65"
    sha256 cellar: :any,                 arm64_linux:       "cb12cd2c7821d3b54283557a605bdbd6bf8452c85ed2e6f22f111751adff09d3"
    sha256 cellar: :any,                 x86_64_linux:      "050c92f487d9c05765ffbdf70d2fdc6f68589b1494b97fcc001b302677b65e28"
  end

  uses_from_macos "swift" => :build, since: :tahoe # swift 6.2+
  uses_from_macos "curl"

  deny_network_access!

  def fetch
    inreplace "Sources/SwiftOutdated/SwiftOutdated.swift", "dev", version.to_s

    system "swift", "package", "resolve", "--disable-sandbox"
  end

  def install
    # FIXME: need to update brew as Swift 6.4.0+ doesn't use ld shim anymore
    if OS.linux?
      args = ENV["HOMEBREW_LIBRARY_PATHS"].to_s.split(":").flat_map { ["-Xlinker", "-L#{it}"] } +
             ENV["HOMEBREW_RPATH_PATHS"].to_s.split(":").flat_map { ["-Xlinker", "-rpath", "-Xlinker", it] }
    end
    system "swift", "build", *args, *std_swift_args
    bin.install ".build/release/swift-outdated"
    generate_completions_from_executable(bin/"swift-outdated", "--generate-completion-script")
  end

  test do
    assert_match "No Package.resolved found", shell_output("#{bin}/swift-outdated 2>&1", 1)
    assert_match version.to_s, shell_output("#{bin}/swift-outdated --version")
  end
end
