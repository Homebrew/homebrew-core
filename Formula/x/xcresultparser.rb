class Xcresultparser < Formula
  desc "Parse binary .xcresult bundles from Xcode builds and test runs"
  homepage "https://github.com/a7ex/xcresultparser"
  url "https://github.com/a7ex/xcresultparser/archive/refs/tags/3.0.1.tar.gz"
  sha256 "e8b3e7492f74eaacd062bd18f98b928244981d236c37d536954b5ae33887da48"
  license "MIT"
  head "https://github.com/a7ex/xcresultparser.git", branch: "main"

  bottle do
    manifest_sha256 "83c6e17f3ec12e4a7428bff3f133d416f95ca8b870980d02db43d3c2eae08325"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bcf887cc53ce66049e3d2f8091f187d40fba9b48f63912501e671e196194d96a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0e21d7045459f714539deaa90362ac0ededd7dbaa00b6bf254b97426682048fb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f93391ba19ae6e1bd6a377f756ee8beca6d6b6a05a529603a64745320da97269"
  end

  depends_on xcode: ["15.0", :build]
  depends_on :macos

  deny_network_access!

  def fetch
    # SwiftPM tries to apply its own sandbox, which cannot nest inside the
    # build sandbox; Homebrew's sandbox still confines the whole process.
    system "swift", "package", "resolve", "--disable-sandbox"
  end

  def install
    system "swift", "build", *std_swift_args
    bin.install ".build/release/xcresultparser"
    pkgshare.install "Tests/XcresultparserTests/TestAssets/test.xcresult"
    generate_completions_from_executable(bin/"xcresultparser", "--generate-completion-script")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/xcresultparser -v")

    cp_r pkgshare/"test.xcresult", testpath
    output = shell_output("#{bin}/xcresultparser --target-info #{testpath}/test.xcresult")
    assert_match "XcresultparserLib", output
    assert_match "XcresultparserTests", output
  end
end
