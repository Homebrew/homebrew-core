class Kubeone < Formula
  desc "Automate cluster operations on all your environments"
  homepage "https://kubeone.io"
  url "https://github.com/kubermatic/kubeone/archive/refs/tags/v1.15.2.tar.gz"
  sha256 "4d93eecdc77de36b7754df6980cc83d11d85965ab160526ed6592a3fd45b71e1"
  license "Apache-2.0"
  head "https://github.com/kubermatic/kubeone.git", branch: "main"

  bottle do
    manifest_sha256 "964bcbe39dbaf918f2c4c05943865145877186fa5c4fc6c20514918c84c48ecd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c878068373dea920ff2f35c19af0af0f886f9920ddc4d0bf92cad1b43418812c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f86d51cefef2e8fbdd4d65271c5da250cb590c55a0c44edb0594e6c42896f93d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a27d6e1f462ee9de1b12ad6b26e23dd79377f01335904b61fe6fb525fc03c4ae"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "479ed7705721d6eeb496e515fc5337ca78b6e46b3e52c0924b80cb8a299303e7"
    sha256 cellar: :any,                 x86_64_linux:      "c46bd315ef30dc10a6ffe7741f41a41a9b247cd5deee02ebe27a158c5f17dddc"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X k8c.io/kubeone/pkg/cmd.version=#{version}
      -X k8c.io/kubeone/pkg/cmd.date=#{time.iso8601}
    ]

    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"kubeone", "completion")
  end

  test do
    test_config = testpath/"kubeone.yaml"

    test_config.write <<~YAML
      apiVersion: kubeone.k8c.io/v1beta2
      kind: KubeOneCluster

      versions:
        kubernetes: 1.30.1
    YAML

    assert_match "apiEndpoint.port must be greater than 0", shell_output("#{bin}/kubeone status 2>&1", 15)

    assert_match version.to_s, shell_output("#{bin}/kubeone version")
  end
end
