class GiteaCli < Formula
  desc "Official command-line tool for Gitea"
  homepage "https://gitea.com/gitea/cli"
  url "https://gitea.com/gitea/cli/archive/v2.1.0.tar.gz"
  sha256 "1e19d30013aaece63d69fdf36e0218344ce609dc87b44dcd332083226c420957"
  license "MIT"
  head "https://gitea.com/gitea/cli.git", branch: "main"

  bottle do
    manifest_sha256 "94c7493ec8247588fbe840a2514ec39b0991698f9007e2acddfeac9f0aa47980"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7c649cffdb0360df7aa2414cd568f28b733be42a0cd5fdea1442900fd8fb8b28"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7c649cffdb0360df7aa2414cd568f28b733be42a0cd5fdea1442900fd8fb8b28"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7c649cffdb0360df7aa2414cd568f28b733be42a0cd5fdea1442900fd8fb8b28"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e7fefa984859edbe1ea1a702308c50632bdcbdc52a58d35984f89dbde181bb1d"
    sha256 cellar: :any,                 x86_64_linux:      "940add3d7104eb7518ba7f10f8a2d61ded49c594f377c897a32786d1a6336c51"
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
