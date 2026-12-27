class NovaFairwinds < Formula
  desc "Find outdated or deprecated Helm charts running in your cluster"
  homepage "https://github.com/FairwindsOps/nova"
  url "https://github.com/FairwindsOps/nova/archive/refs/tags/v3.13.1.tar.gz"
  sha256 "5a2de8cd2b8be747eff04f980cbb9d62e7a094dae3fb5817ca29f6e2ac2f112c"
  license "Apache-2.0"
  head "https://github.com/FairwindsOps/nova.git", branch: "master"

  bottle do
    manifest_sha256 "fbe462147bb2d907150d51ab77c4348415b90a2ba0b8836c2878936e993997fb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "88a0bed8dc8920b28ad7f62c7bc43032ba6d04ee5e9ebc80a0d182809931ede0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "88a0bed8dc8920b28ad7f62c7bc43032ba6d04ee5e9ebc80a0d182809931ede0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "88a0bed8dc8920b28ad7f62c7bc43032ba6d04ee5e9ebc80a0d182809931ede0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3aaf89deda34b13bbc3551be46e5eb363bae6c40359c4fa0b40e02ad69855534"
    sha256 cellar: :any,                 x86_64_linux:      "10f8215b3313e06fa1b49e3e00d5c5151c6770a5f4fcf9dffe008d24dea1c473"
  end

  depends_on "go" => :build

  conflicts_with "open-simh", because: "both install `nova` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version} -X main.commit=#{tap.user}"
    system "go", "build", *std_go_args(output: bin/"nova", ldflags:)

    generate_completions_from_executable(bin/"nova", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/nova version")

    system bin/"nova", "generate-config", "--config=nova.yaml"
    assert_match "chart-ignore-list: []", (testpath/"nova.yaml").read

    output = shell_output("#{bin}/nova find --helm 2>&1", 255)
    assert_match "try setting KUBERNETES_MASTER environment variable", output
  end
end
