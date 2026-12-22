class GiteaCli < Formula
  desc "Official command-line tool for Gitea"
  homepage "https://gitea.com/gitea/cli"
  url "https://gitea.com/gitea/cli/archive/v2.3.0.tar.gz"
  sha256 "ec59eb0e8163bb396274e926427e246e75081d53a80007188e5a064e3a64f976"
  license "MIT"
  head "https://gitea.com/gitea/cli.git", branch: "main"

  bottle do
    manifest_sha256 "02f60a75df89091e0bd75d8ed31668c25975a8742b846b03561a79e51f2ccb45"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b8db248773bcd45ccbba87871ee5e3f1dc83fbba9eb424675630160a616ee3db"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b8db248773bcd45ccbba87871ee5e3f1dc83fbba9eb424675630160a616ee3db"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b8db248773bcd45ccbba87871ee5e3f1dc83fbba9eb424675630160a616ee3db"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "389d30f3288f44b5eb11b43b3fc5a1556e68661731eef04bd4fd19d7e2ec0fef"
    sha256 cellar: :any,                 x86_64_linux:      "2824035bcdbba7a80fb35c82ab2a20973f309350a53d426e7aeef9ba2af3951a"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X gitea.dev/cli/internal/version.Version=#{version}]
    system "go", "build", *std_go_args(ldflags:, output: bin/"gt"), "./cmd/gt"
    generate_completions_from_executable(bin/"gt", shell_parameter_format: :cobra)
    (man1/"gt.1").write Utils.safe_popen_read(bin/"gt", "man")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gt --version")
    ENV["GITEA_CLI_CONFIG_DIR"] = testpath
    assert_match (testpath/"config.yml").to_s, shell_output("#{bin}/gt config path")
  end
end
