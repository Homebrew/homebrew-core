class NovaFairwinds < Formula
  desc "Find outdated or deprecated Helm charts running in your cluster"
  homepage "https://github.com/FairwindsOps/nova"
  url "https://github.com/FairwindsOps/nova/archive/refs/tags/v3.13.0.tar.gz"
  sha256 "b3d2dffcc1e45b72187e641d3876b08b084e6abb0c512f064459e98015ed0cb1"
  license "Apache-2.0"
  head "https://github.com/FairwindsOps/nova.git", branch: "master"

  bottle do
    manifest_sha256 "3c26bcc63117039f062d4998ae0ae34bbbf3995bbd714c523176a53ec95096ac"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8168a34ef3c13a9377b886e38a71494d09b6f039d42cfd32eebea2300c5a294b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8168a34ef3c13a9377b886e38a71494d09b6f039d42cfd32eebea2300c5a294b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8168a34ef3c13a9377b886e38a71494d09b6f039d42cfd32eebea2300c5a294b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c8c70dd4b1d1685a511194c7d1dce6ef04bea4f75df12ae4903da47ce1e2abb4"
    sha256 cellar: :any,                 x86_64_linux:      "bfe891acdb3260cd5f488b026a2402f3c1e317199a18734411d03f3bb2c18213"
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
