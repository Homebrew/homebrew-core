class Xctesthtmlreport < Formula
  desc "Xcode-like HTML report for Unit and UI Tests"
  homepage "https://github.com/XCTestHTMLReport/XCTestHTMLReport"
  url "https://github.com/XCTestHTMLReport/XCTestHTMLReport/archive/refs/tags/v4.0.1.tar.gz"
  sha256 "24cabfdb34107f4fc0a0ea3829129fd297f126fde7697a079e2b95fc427cf25b"
  license "MIT"
  head "https://github.com/XCTestHTMLReport/XCTestHTMLReport.git", branch: "main"

  bottle do
    manifest_sha256 "846849c27b1eea055c74937cd20075e4fa9ed0eabc7f6091e16a6dd8339d6203"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b3015180b049bcbe34c742fe3cca7efb4e4535daecbf314f6f30027d583d8ebb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3511e0946705b099d5a88b5d525ae661ddbd5febb6695bdcaae48e0f1af097f9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "207c0263c41462e99c73b3446f20ce5e62a0663f3d24be60aa281e5c039c98c3"
  end

  depends_on :macos
  depends_on xcode: "16.0"
  uses_from_macos "swift"

  resource "homebrew-testdata", :test do
    url "https://pub-0b56a3a43f5b4adc91c743afc384fe1a.r2.dev/SanityResults.xcresult.tar.gz"
    sha256 "e04a42a99dc05910aa31e6819016e5a481553d27d0dde121840f36fdb58e57b7"
  end

  # `test do` block downloads a test fixture resource
  allow_network_access! :test

  def fetch
    # SwiftPM tries to apply its own sandbox, which cannot nest inside the
    # build sandbox; Homebrew's sandbox still confines the whole process.
    system "swift", "package", "resolve", "--disable-sandbox"
  end

  def install
    system "swift", "build", *std_swift_args
    bin.install ".build/release/xchtmlreport"
    generate_completions_from_executable(bin/"xchtmlreport", "--generate-completion-script")
  end

  test do
    resource("homebrew-testdata").stage("SanityResult.xcresult")
    # It will generate an index.html file
    system bin/"xchtmlreport", "-r", "SanityResult.xcresult"
    assert_path_exists testpath/"index.html"
  end
end
