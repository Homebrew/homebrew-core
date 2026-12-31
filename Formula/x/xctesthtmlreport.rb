class Xctesthtmlreport < Formula
  desc "Xcode-like HTML report for Unit and UI Tests"
  homepage "https://github.com/XCTestHTMLReport/XCTestHTMLReport"
  url "https://github.com/XCTestHTMLReport/XCTestHTMLReport/archive/refs/tags/v4.1.0.tar.gz"
  sha256 "b4ac181bb736656c440bfbef092f4809b709310b9e614740fd31067378009cd4"
  license "MIT"
  head "https://github.com/XCTestHTMLReport/XCTestHTMLReport.git", branch: "main"

  bottle do
    manifest_sha256 "f38adeb5d475e9f5f51e846997d5839cd9d1505207bd6ba79eb06586c59dcb9e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d8550dd1bba8846bd89e19101ea20cf9aef309a047f3a950cd80820576fcedec"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "846a02844123f33120292eebd476a94385f08eed7d33e618c3cd278fd31b0ab3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "55e2ac027f11ab5db5b0bc3da9d22fb1c94cd6b1f67d247faa7cb160ab37db76"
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
