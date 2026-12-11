class OsctrlCli < Formula
  desc "Fast and efficient osquery management"
  homepage "https://osctrl.net"
  url "https://github.com/jmpsec/osctrl/archive/refs/tags/v0.7.1.tar.gz"
  sha256 "7221d5d8cbf54ab056384d7ee0cd1cfc95ef3421905ffc2b8079a426e5bad061"
  license "MIT"
  head "https://github.com/jmpsec/osctrl.git", branch: "develop"

  bottle do
    manifest_sha256 "4a26ce3418694592d91dd01fd53adf4fc6bd3d7b1d6956631c28f53fdfdfac9e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d49b4ddfae309378c989e774b6958de7086436898cd4d045f01f6e7849972033"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0e1fa5c06964efe2ce8d4cbf86b16154267bb074b20fd40fd0e22376ee4ca095"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2fc6b4cf9848b74cee689ffe27c3622bc35a77c03e4bfc8f6c691c1a668af66c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "822647f8d5254071f306f5f00b6b4243f2e83105b38e33673ff8a9ea25041827"
    sha256 cellar: :any,                 x86_64_linux:      "07cb8877985420db7004eea01f1de4d86873847ac826a55a1bbce2189edc5d79"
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
