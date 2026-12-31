class OsctrlCli < Formula
  desc "Fast and efficient osquery management"
  homepage "https://osctrl.net"
  url "https://github.com/jmpsec/osctrl/archive/refs/tags/v0.7.3.tar.gz"
  sha256 "f430000a2570912231b16cd6bcdd3495c300d735d5b273124bc639dc6177f5eb"
  license "MIT"
  head "https://github.com/jmpsec/osctrl.git", branch: "develop"

  bottle do
    manifest_sha256 "96382d75006c2247bed4facad487939549327362423044c8d3957b2d8b804562"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5d71232a2c8563b67cec86ed3fbf51c7f6efb7e1b4203adf6666c1b03a9311ea"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "62b8ea8701d48a3b6bab79c220139ca38aef02a10aa8d040c91ee90d67f4793f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ef489dbd095c4ef2d904abafc4d9328a43a7367e89ee5a03acf2a5a0c7da3237"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f59fc7542a74d20b4789620bddc790d5c3e1067ae9db7c7e1a210683a2a1541d"
    sha256 cellar: :any,                 x86_64_linux:      "6c124f0833e53245c9a9722db71042795da6fa98629f9fc7fdfa0052c472e66e"
  end

  depends_on "go" => :build

  deny_network_access!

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
    system "go", "build", *std_go_args(ldflags:), "./cmd/cli"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/osctrl-cli --version")

    output = shell_output("#{bin}/osctrl-cli check-db 2>&1", 1)
    assert_match "failed to create backend", output
  end
end
