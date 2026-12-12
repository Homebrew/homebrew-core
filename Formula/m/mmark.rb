class Mmark < Formula
  desc "Powerful markdown processor in Go geared towards the IETF"
  homepage "https://github.com/mmarkdown/mmark"
  url "https://github.com/mmarkdown/mmark/archive/refs/tags/v2.2.50.tar.gz"
  sha256 "236498e7013d30186685afb8fcd65e9aa5898dd9df4a215f8b6d2d7e1d0fad8f"
  license "BSD-2-Clause"
  head "https://github.com/mmarkdown/mmark.git", branch: "master"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "a15b0190a734880a79e0ab97c01b28e2049529124ca5d7d7f2d7ef60bbbadb0d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9cfac01743d1e07e39fb6f28b9d8d553760a9678be5135ce83828c7855d06724"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9cfac01743d1e07e39fb6f28b9d8d553760a9678be5135ce83828c7855d06724"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9cfac01743d1e07e39fb6f28b9d8d553760a9678be5135ce83828c7855d06724"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "616c6f6611a259a5c3a0d89666a23debd3b396382d524e3512138e6699d67579"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "787d43cc9a6350f7fdeeb15eecde6077065f81456da3d7b8f465616017b5fe19"
  end

  depends_on "go" => :build

  resource "homebrew-test", :test do
    url "https://raw.githubusercontent.com/mmarkdown/mmark/v2.2.19/rfc/2100.md"
    sha256 "0e12576b4506addc5aa9589b459bcc02ed92b936ff58f87129385d661b400c41"
  end

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
    man1.install "mmark.1"
  end

  test do
    resource("homebrew-test").stage do
      assert_match "The Naming of Hosts", shell_output("#{bin}/mmark -ast 2100.md")
    end
  end
end
