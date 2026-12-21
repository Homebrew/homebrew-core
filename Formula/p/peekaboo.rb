class Peekaboo < Formula
  desc "macOS screen capture, accessibility inspection and UI automation"
  homepage "https://peekaboo.sh/"
  url "https://github.com/openclaw/Peekaboo.git",
      tag:      "v4.10.0",
      revision: "c409a8f6adf99a142af54cf6bfe11172d2fc7855"
  license "MIT"
  head "https://github.com/openclaw/Peekaboo.git", branch: "main"

  bottle do
    manifest_sha256 "f62b7c6abb26f9a5ad2d7589e2a6c2f13847b41d045faee8a821cf9c7e5ff37e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "608dd8705fd8be24915031b2fe9b98b0ced6aebb563c2fbf7e97699fcfc8fae5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "21753d85e03f23e3b767d11fd610e2d8985cd9b869f42e2537557928f70f2019"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d8ee0c2988d3379610cb246da72e9fb671a9edf5042c2c910f14f112b2ceb8b3"
  end

  depends_on xcode: ["26.0", :build]
  depends_on macos: :sequoia

  deny_network_access!

  def fetch
    # SwiftPM tries to apply its own sandbox, which cannot nest inside the
    # build sandbox; Homebrew's sandbox still confines the whole process.
    system "swift", "package", "--package-path", "Apps/CLI", "resolve", "--disable-sandbox"
  end

  def install
    cd "Apps/CLI" do
      system "swift", "build", "--product", "peekaboo", *std_swift_args
      libexec.install ".build/release/peekaboo"
    end

    # The binary links `@rpath/libswiftCompatibilitySpan.dylib`, which macOS 15
    # does not ship. Bundle it beside the binary as upstream does.
    system "xcrun", "swift-stdlib-tool", "--copy", "--scan-executable", libexec/"peekaboo",
           "--platform", "macosx", "--destination", libexec
    deuniversalize_machos libexec/"libswiftCompatibilitySpan.dylib"
    bin.install_symlink libexec/"peekaboo"

    generate_completions_from_executable(bin/"peekaboo", "completions")
  end

  test do
    ENV["PEEKABOO_CONFIG_DIR"] = testpath/".peekaboo"

    assert_match "Peekaboo #{version}", shell_output("#{bin}/peekaboo --version")

    system bin/"peekaboo", "config", "init"
    assert_path_exists testpath/".peekaboo/config.json"
    assert_match "Configuration is valid", shell_output("#{bin}/peekaboo config validate")
  end
end
