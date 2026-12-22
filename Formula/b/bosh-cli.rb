class BoshCli < Formula
  desc "Cloud Foundry BOSH CLI v2"
  homepage "https://bosh.io/docs/cli-v2/"
  url "https://github.com/cloudfoundry/bosh-cli/archive/refs/tags/v7.11.5.tar.gz"
  sha256 "f8debea31845aafdc9046e6e39bb97281e41c80edb8a7a1ff7d2b8c30c84c677"
  license "Apache-2.0"
  head "https://github.com/cloudfoundry/bosh-cli.git", branch: "main"

  bottle do
    manifest_sha256 "3abdf62b2059e67fdd546b461da761c94ebe884bddc3da9f759b3807903ee29f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5a81649624c013c5b249ca05cfd9b4e2730095d953a3f7cea34336d13817ff92"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5a81649624c013c5b249ca05cfd9b4e2730095d953a3f7cea34336d13817ff92"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5a81649624c013c5b249ca05cfd9b4e2730095d953a3f7cea34336d13817ff92"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3e2a19d79b93344489899904ebf74cc9f99aa9521dc6099a15a5ec95b8be2477"
    sha256 cellar: :any,                 x86_64_linux:      "48a458c84d427414e4e2cec8d7d93f2c173d871cfba69cd0bfe7c882fe8b712f"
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
