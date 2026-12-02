class RancherCli < Formula
  desc "Unified tool to manage your Rancher server"
  homepage "https://github.com/rancher/cli"
  url "https://github.com/rancher/cli/archive/refs/tags/v2.16.0.tar.gz"
  sha256 "e49dba69a763fbbf3c9e6fcca1062a7d1454908787f87112aab7880fb78faa92"
  license "Apache-2.0"
  head "https://github.com/rancher/cli.git", branch: "main"

  # Upstream creates releases that use a stable tag (e.g., `v1.2.3`) but are
  # labeled as "pre-release" on GitHub before the version is released, so it's
  # necessary to use the `GithubLatest` strategy.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "d70175efd5d07bb4f1994cdb66b15def56f7891497611686d5c8d93d1894fbd9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d8695443bbc69ed2c845e543c012a9370007a1a74eafb830bce08163f9e8c05c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ede956e6e6acf0159831d6aa1ee9ecba36b3bdb0a922caaec55c4a3447f3b86c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "80a298d2eb207c77aa794e6def2901bb79d97ebe6203b25dd4d8fc3cd2d4ed07"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b0ed1222b91c24f92f3307255d117c71391e6e79107f7a91fd8e27ddc0847b93"
    sha256 cellar: :any,                 x86_64_linux:      "76ea639b88d93e781f1b0b19dc2bedb7f1dbda044ee680c8a52dc17b6b5200bf"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.VERSION=#{version}", output: bin/"rancher")
  end

  test do
    assert_match "failed to parse SERVERURL", shell_output("#{bin}/rancher login localhost -t foo 2>&1", 1)
    assert_match "invalid token", shell_output("#{bin}/rancher login https://127.0.0.1 -t foo 2>&1", 1)
  end
end
