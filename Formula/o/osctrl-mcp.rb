class OsctrlMcp < Formula
  desc "Fast and efficient osquery management"
  homepage "https://docs.osctrl.net/components/osctrl-mcp/"
  url "https://github.com/jmpsec/osctrl/archive/refs/tags/v0.7.2.tar.gz"
  sha256 "9deeff1b36eec10719f7c076ece917e1cfbd50bbe8043a3aa73b0534821005cf"
  license "MIT"
  head "https://github.com/jmpsec/osctrl.git", branch: "develop"

  bottle do
    manifest_sha256 "8abe39bbd74ae3db1f52efd2342732d1e42fbdb39a7e5e9c75eb809264aaacd9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "08614d414d248e63c794ed9ce3b5ba434174e447c3315b2a173ca3d84d20d69b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3fe20f04803e23284c505437137ecac66dd825cb59cfea54c135cf62d4cad95e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "004948e4a02ab1789ce6dffb89be366f76c947b6fa706f797bd39666d85e768b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "109271eb2a0b02267f4f892df0c8c9a0e081900ec04b9e2ff162e8370d99f74b"
    sha256 cellar: :any,                 x86_64_linux:      "9fa896c6f6caae6d7cf200dc8ccd899d00c650dfc715bb20be10e92e4694543f"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    commit = build.head? ? Utils.git_head : Utils::Git.get_tar_commit_id(cached_download)
    ldflags = %W[
      -X main.buildVersion=#{version}
      -X main.buildCommit=#{commit}
      -X main.buildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/mcp"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/osctrl-mcp --version")

    output = shell_output("#{bin}/osctrl-mcp --api-url aaa 2>&1", 1)
    assert_match "no API token", output
  end
end
