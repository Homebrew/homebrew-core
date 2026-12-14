class BitbucketCli < Formula
  desc "CLI for Bitbucket Cloud and Data Center"
  homepage "https://github.com/avivsinai/bitbucket-cli"
  url "https://github.com/avivsinai/bitbucket-cli/archive/refs/tags/v0.42.6.tar.gz"
  sha256 "6f56010755d425efab0ce901ab7c1955b3245f04127c578e1c8ba5af0167f453"
  license "MIT"
  head "https://github.com/avivsinai/bitbucket-cli.git", branch: "master"

  bottle do
    manifest_sha256 "38c5e1583fb7a27ffe615f106b1e4e43ea8ce022a037e0169ff309f78fa1af42"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "42c73800a6af28f52bd5ff055f6d40db03082da3a98d76a30767050b6abb012d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "deb6fb54a2f3bfbf36ab371d5aa65569fc9d14f21c34aa06ad7a5b91d20ee4b4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0a71b491a0090c8bbf6ddeeb59fbf25475ac9d44855e397ada0be60ed3a8136f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b687003fbe42256f9562dfd0d86e722bd9ae5391c71b9fb00d7fb827937eba4d"
    sha256 cellar: :any,                 x86_64_linux:      "ff532912712cfc639ed662a7f360e1e464cd1e30900b30f1c50ba979fe29dc1b"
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
