class Xctesthtmlreport < Formula
  desc "Xcode-like HTML report for Unit and UI Tests"
  homepage "https://github.com/XCTestHTMLReport/XCTestHTMLReport"
  url "https://github.com/XCTestHTMLReport/XCTestHTMLReport/archive/refs/tags/v4.0.0.tar.gz"
  sha256 "611b71e1611f5037b081b93890a42d80e0c910ac4be6c9d1bc1dbe4ff7c4a6c4"
  license "MIT"
  head "https://github.com/XCTestHTMLReport/XCTestHTMLReport.git", branch: "main"

  bottle do
    manifest_sha256 "374ef9865884eee1563ad32600523ef0211901320d724b68d0c618e338a3522f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d5e7f9459b054f2b224344ae7b974aaba26b3a81b4f51c2462e93036e9625d4c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b207d2e506364eab5f53021fb1b2ad02bdf85415607a5387a20f5198ffd35fde"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c2b21db01870e28851b191d7575931acd9a7a2725085dc428484aafd95a048bd"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:      "2b1cb87b9a07ebb30ac9a7319f61c92009580ff09aa1c7048770a4ab9d1191c6"
    sha256 cellar: :any_skip_relocation, sonoma:            "2f1553c24536f6f0244ed7b166d671d9fd8db8472465a71b5b0d1334bf5f949e"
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
    # The tagged Version.swift is not updated on release (it says 4.0.0-pre).
    inreplace "Sources/XCTestHTMLReport/Version.swift", /let version = ".*"/, "let version = \"#{version}\""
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
