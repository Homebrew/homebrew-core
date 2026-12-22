class BitbucketCli < Formula
  desc "CLI for Bitbucket Cloud and Data Center"
  homepage "https://github.com/avivsinai/bitbucket-cli"
  url "https://github.com/avivsinai/bitbucket-cli/archive/refs/tags/v0.43.1.tar.gz"
  sha256 "3c83caa5797e6512607062afdf838452f43790adf2f86b6aab34ee81d751132a"
  license "MIT"
  head "https://github.com/avivsinai/bitbucket-cli.git", branch: "master"

  bottle do
    manifest_sha256 "462974d583ecd9197d2940407dfd22fb65087d34c5b306c5fb15d342ad344e2e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6ee2802ded46309efe84ff75c81a21f6d2cfd95acf64cf4a015851d7d022eab4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "94048b3dffe334e7438614529e32f80c28c225b4b6a44b218d0169385784ff7d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8ea5105da39d8a684fb4d8b9683b147bc733af6b9e4c85eaa39519b951788c95"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d05423b09c6dd3506247a2db205cf321cb33f3f23a70839ffc2df58e24bbdb4d"
    sha256 cellar: :any,                 x86_64_linux:      "94e259a055927c961893692225e132d0458fda6ae936b5037b7947b94245a994"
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
