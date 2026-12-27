class BitbucketCli < Formula
  desc "CLI for Bitbucket Cloud and Data Center"
  homepage "https://github.com/avivsinai/bitbucket-cli"
  url "https://github.com/avivsinai/bitbucket-cli/archive/refs/tags/v0.45.0.tar.gz"
  sha256 "90da728100873429a844a0d0d6e39ca0ae1bc74be9cc3ac3e03ab306d295a3f3"
  license "MIT"
  head "https://github.com/avivsinai/bitbucket-cli.git", branch: "master"

  bottle do
    manifest_sha256 "8666fa88bb1e030b85f3b5e2bb077e70c0891ca54880ce796f2a6366d055d4f7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "95e26d017575febb1401891e3573be914f54e7a490d55d9300c9360be1106118"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dbbba76efc796a9f53f10c15e4a7d30bb8707a51ea7b568836e9d16462db0e24"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "74a8265157af9739a15bb4b94f30f5212d444526d1489365d63069f39698cf72"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2d521815f77e785aa4c69495940eb58b4b40948840b5454ab11034739965e52f"
    sha256 cellar: :any,                 x86_64_linux:      "4f6b367e6c55b8648bf28b051269af3a1280f248db693760d1400b61f5d780cd"
  end

  depends_on "go" => :build

  conflicts_with "bkt", because: "both install `bkt` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/avivsinai/bitbucket-cli/internal/build.versionFromLdflags=#{version}
      -X github.com/avivsinai/bitbucket-cli/internal/build.dateFromLdflags=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"bkt"), "./cmd/bkt"
    generate_completions_from_executable(bin/"bkt", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/bkt --version")
    assert_match "No contexts configured", shell_output("#{bin}/bkt context list")
    assert_match "no active context", shell_output("#{bin}/bkt repo list 2>&1", 1)
  end
end
