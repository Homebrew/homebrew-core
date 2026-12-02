class NelmAT1 < Formula
  desc "Kubernetes deployment tool that manages and deploys Helm Charts"
  homepage "https://github.com/werf/nelm"
  # Check stable version at https://github.com/werf/nelm/blob/main/trdl_channels.yaml
  url "https://github.com/werf/nelm/archive/refs/tags/v1.32.0.tar.gz"
  sha256 "f13e23044c31fe82bf438fdee8c183e9adf3726032c3b64af896aa274b3da22f"
  license "Apache-2.0"

  # Track the stable channel of official Nelm binaries. This accounts for the
  # delay between a https://github.com/werf/nelm/blob/main/trdl_channels.yaml
  # update and successful release:trdl-publish workflow run.
  livecheck do
    url "https://tuf.nelm.sh/targets/channels/1/stable"
    regex(/^v?(1(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "a9f71f6e3ae6a7574d2474a91954ca9203d5731688f7c3bf885f61653743ee5c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b2e848d6688a524276a626ba9d7c69a484b3d741c992d40dcb6df06358f40eba"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e7cd1249ad08bcbeb502ff1f0b6992148d7b86d6c83cd79077df11755c66fb2f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "67b282d77da72082bc3e22d391f877280bf0c1961524b4e848880cd744ccfdcc"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "70cb76ffa687cf1f70efe458d550cd9aeb13b5c0fbbb4e2ba4e9f75b9efb7e1a"
    sha256 cellar: :any,                 x86_64_linux:      "44f30d6cab5f19f194ca27e7b5de70b7413020299bebaf0cd546e586ebd00b51"
  end

  keg_only :versioned_formula

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/werf/nelm/pkg/common.Version=#{version}]
    system "go", "build", *std_go_args(ldflags:, output: bin/"nelm"), "./cmd/nelm"

    generate_completions_from_executable(bin/"nelm", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/nelm version")

    (testpath/"Chart.yaml").write <<~YAML
      apiVersion: v2
      name: mychart
      version: 1.0.0
      dependencies:
      - name: cert-manager
        version: 1.13.3
        repository: https://127.0.0.1
    YAML
    assert_match "Error: no cached repository", shell_output("#{bin}/nelm chart dependency download 2>&1", 1)
  end
end
