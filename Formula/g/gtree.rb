class Gtree < Formula
  desc "Generate directory trees and directories using Markdown or programmatically"
  homepage "https://ddddddo.github.io/gtree/"
  url "https://github.com/ddddddO/gtree/archive/refs/tags/v1.14.10.tar.gz"
  sha256 "0da78a547d41313a6580bf0c3d36992683eb041e669f6cd848ca015a789f862b"
  license "BSD-2-Clause"
  head "https://github.com/ddddddO/gtree.git", branch: "master"

  bottle do
    manifest_sha256 "66fe5feafd58f8848e6e70d5899a80377c39d33bcbadf270dff0a56e5145fd67"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d56e098c2e608a5cc38b012d4ab5b0d2ebe630912dcb47570150f47790784083"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d56e098c2e608a5cc38b012d4ab5b0d2ebe630912dcb47570150f47790784083"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d56e098c2e608a5cc38b012d4ab5b0d2ebe630912dcb47570150f47790784083"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fca03ebaf9c1d1f1d17347e30645eda2ec9efea875f7d079a6f8a5ab81533927"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3954fbbbbeed9f97228d1d92ea0080ba4c3251fc412058e638358aa314853c80"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.Version=#{version} -X main.Revision=#{tap.user}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/gtree"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gtree version")

    assert_match "testdata", shell_output("#{bin}/gtree template")
  end
end
