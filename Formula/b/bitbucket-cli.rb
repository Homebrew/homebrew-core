class BitbucketCli < Formula
  desc "CLI for Bitbucket Cloud and Data Center"
  homepage "https://github.com/avivsinai/bitbucket-cli"
  url "https://github.com/avivsinai/bitbucket-cli/archive/refs/tags/v0.42.3.tar.gz"
  sha256 "d6f52dd2df2289500f7ed264df372b3fbcf4622f1c720fdfeebf374b67068747"
  license "MIT"
  head "https://github.com/avivsinai/bitbucket-cli.git", branch: "master"

  bottle do
    manifest_sha256 "63e73274e8050a524794f9724e0156770d0a0d063b2bf77d254839124c1d072b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "acafb359a7293a1eedbcfd947be28eeb8464af64174828e4189dfeb5adc29d2a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "006073de18cd829d24b0130833f8a78a021d3e8a44cd70e47d94991cda9934b6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bb10365f19461dffbef3cff15a4dbfad95317d2a5a72b03a5a001df87de4422d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6724d26b6340ad9e9c656f58946385529cb927d5f9553a131ee24b20acf3ad34"
    sha256 cellar: :any,                 x86_64_linux:      "6c373034f20dcc929ce26cb175da2520d355865af499639585113bdd493b0337"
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
