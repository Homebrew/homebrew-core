class BitbucketCli < Formula
  desc "CLI for Bitbucket Cloud and Data Center"
  homepage "https://github.com/avivsinai/bitbucket-cli"
  url "https://github.com/avivsinai/bitbucket-cli/archive/refs/tags/v0.43.1.tar.gz"
  sha256 "3c83caa5797e6512607062afdf838452f43790adf2f86b6aab34ee81d751132a"
  license "MIT"
  head "https://github.com/avivsinai/bitbucket-cli.git", branch: "master"

  bottle do
    manifest_sha256 "8f927857f78f5546afa2224d80146933cd23bf53661126dd6d8d84145b7f6b64"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4305f1b78c2fd51361d2495d309d7b88d4af361fc5cbdc1ccf461d593c79a9f0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3cf4cdb15c2940239d2273e705b8204ad453af9facacc4ff0e46ad6e3f3040a3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "50c9e3cc87fbce1f48a4856da6257b797c37a5d42f46a6a4927766cbe0b48c2f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cee48c969fb92803eb44d5078009caee3636998c03eb8dd9f5b6ae1a376f1328"
    sha256 cellar: :any,                 x86_64_linux:      "6b694c430376ed7a00d9a75aa042a02dad35fac42b7d0d07605df7f57ee952c2"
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
