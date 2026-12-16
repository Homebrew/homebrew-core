class GiteaCli < Formula
  desc "Official command-line tool for Gitea"
  homepage "https://gitea.com/gitea/cli"
  url "https://gitea.com/gitea/cli/archive/v2.2.0.tar.gz"
  sha256 "052483a18b1c9db50db323fe46482be9e7499bc6df63560b647992a9b09738ad"
  license "MIT"
  head "https://gitea.com/gitea/cli.git", branch: "main"

  bottle do
    manifest_sha256 "8d0b69c69d52c7b3af1a6806e2819c1e48d3abd9c9bd07b3f77b4300bd1f78a9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "74e3c5daa6980f4187a046731ae254039bc59f22be14909731f61bfd824d2b40"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "74e3c5daa6980f4187a046731ae254039bc59f22be14909731f61bfd824d2b40"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "74e3c5daa6980f4187a046731ae254039bc59f22be14909731f61bfd824d2b40"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b27862ac382206be91fda2f84faba0facd8330c8af4785f9888e32b820092ba8"
    sha256 cellar: :any,                 x86_64_linux:      "e1962d84a55d484c7eb8edf3ee4afb9d5a93229b6b56e7fe697700dd84ad1eab"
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
