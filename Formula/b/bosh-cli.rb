class BoshCli < Formula
  desc "Cloud Foundry BOSH CLI v2"
  homepage "https://bosh.io/docs/cli-v2/"
  url "https://github.com/cloudfoundry/bosh-cli/archive/refs/tags/v7.11.4.tar.gz"
  sha256 "356ea1081203ed59a1bd92e76c393780fdb84e3eb2eb2a00d2978e6650117bd5"
  license "Apache-2.0"
  head "https://github.com/cloudfoundry/bosh-cli.git", branch: "main"

  bottle do
    manifest_sha256 "fea6925f82814265d057140419223a9544a0bad201fa8af75cf32d5a41652aaa"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "21801b0f6b0600a62365537bf971474e209399716476814d2a97481f641fc295"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "21801b0f6b0600a62365537bf971474e209399716476814d2a97481f641fc295"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "21801b0f6b0600a62365537bf971474e209399716476814d2a97481f641fc295"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2a1918381d56cc61452a280ad9e9289c20383e57b2ab06bdd219e81c090d6f8b"
    sha256 cellar: :any,                 x86_64_linux:      "9a5235f4de6a8c24f7eb2277031604c6b7c8eb8ada1bef356bd19a36502de63d"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # https://github.com/cloudfoundry/bosh-cli/blob/master/ci/tasks/build.sh#L23-L24
    inreplace "cmd/version.go", "[DEV BUILD]", "#{version}-#{tap.user}-#{time.iso8601}"
    system "go", "build", *std_go_args

    generate_completions_from_executable(bin/"bosh-cli", shell_parameter_format: :cobra)
  end

  test do
    system bin/"bosh-cli", "generate-job", "brew-test"
    assert_path_exists testpath/"jobs/brew-test"

    assert_match version.to_s, shell_output("#{bin}/bosh-cli --version")
  end
end
