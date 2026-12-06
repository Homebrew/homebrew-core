class BitbucketCli < Formula
  desc "CLI for Bitbucket Cloud and Data Center"
  homepage "https://github.com/avivsinai/bitbucket-cli"
  url "https://github.com/avivsinai/bitbucket-cli/archive/refs/tags/v0.42.0.tar.gz"
  sha256 "9d5042f6bde9e157b8023a951288f332b43b96ca98ffe9bc9daf78a563ca3e3e"
  license "MIT"
  head "https://github.com/avivsinai/bitbucket-cli.git", branch: "master"

  bottle do
    manifest_sha256 "a6e21c7f8d5d7a4e671363807dbeafd4d5dab07e9d9232ae194f770f97f676b5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bb9c564998b20fb8c6843d4fec12e826a6d5b91a2102140cf3488f7b45f185c4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e2ccaea355a45a6c36956ce4a9c43a27056a0160d5a78c475c2899c32259f32c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1bd1bc0b6aeb498508a71ab5c8db6b21a9dbc51fc3ef872ad9dd212e4b38fbb5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3583ae34cd324253b7dcad6ad443589dfbc6dec83e71bb6f331127415cb3c6f6"
    sha256 cellar: :any,                 x86_64_linux:      "819e6623d702d4f20198093a2e10e9b7ce33026123c7317c96b79be0d25d8482"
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
