class Zot < Formula
  desc "Lightweight coding agent harness written in Go"
  homepage "https://www.zot.sh/"
  url "https://github.com/patriceckhart/zot/archive/refs/tags/v0.5.7.tar.gz"
  sha256 "54cd33cec9ef39bf11805eb8d7d3e3c9b6cd20a223945b357474892911e33818"
  license "MIT"
  head "https://github.com/patriceckhart/zot.git", branch: "main"

  bottle do
    manifest_sha256 "06135c44e4d7910f4370772e853582f24e706cc30e91f9cff61cf7385b973aa0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ee45bfc8a5afda7f82af66e330afc0d05718d5d5f624d6d9fae8b6659867aad4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ee45bfc8a5afda7f82af66e330afc0d05718d5d5f624d6d9fae8b6659867aad4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ee45bfc8a5afda7f82af66e330afc0d05718d5d5f624d6d9fae8b6659867aad4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "825ba5faf8a8ffce47489590f9acf8d5fec1f64dbf9b0145d289eaf3c004e951"
    sha256 cellar: :any,                 x86_64_linux:      "32ec22b43d7725f8412519353f4d007fadae1cdfae1b5e9ef85174dd3ca3329d"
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
