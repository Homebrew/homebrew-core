class Zot < Formula
  desc "Lightweight coding agent harness written in Go"
  homepage "https://www.zot.sh/"
  url "https://github.com/patriceckhart/zot/archive/refs/tags/v0.5.14.tar.gz"
  sha256 "c4f0bff564a8134a52aa81dfd3b1ee32fac1157c809560a1ba05a7be4f72dc2f"
  license "MIT"
  head "https://github.com/patriceckhart/zot.git", branch: "main"

  bottle do
    manifest_sha256 "71c1f61243bc1d413aab59427c6f38982ac8d95db75c65a4f12a95e275a25c19"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0a5ccec5891ba44c06c74e014d139e893501de78da483bcba04d52cbd4cf1ba3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0a5ccec5891ba44c06c74e014d139e893501de78da483bcba04d52cbd4cf1ba3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0a5ccec5891ba44c06c74e014d139e893501de78da483bcba04d52cbd4cf1ba3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "219c57e4275614be9585fb71da3088495a7d0f348e6e268247b0163c28b0455f"
    sha256 cellar: :any,                 x86_64_linux:      "2017bd457d89a7a2b48f7769aebb99627ef67e4934beb9283d3a597e6a0c968b"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}"), "./cmd/zot"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/zot --version")
    assert_match "zot: no credential for anthropic", shell_output("#{bin}/zot rpc 2>&1", 1)
  end
end
