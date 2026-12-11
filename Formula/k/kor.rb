class Kor < Formula
  desc "CLI tool to discover unused Kubernetes resources"
  homepage "https://github.com/yonahd/kor"
  url "https://github.com/yonahd/kor/archive/refs/tags/v0.7.2.tar.gz"
  sha256 "4e1287df86f69cea2bcb7040b36103c6b4ff703e6c60b4a4e7ef4ed58cc808fe"
  license "MIT"
  head "https://github.com/yonahd/kor.git", branch: "main"

  bottle do
    manifest_sha256 "ade97ae16d6d386585842734954851820ed06f560ab4ec281a5a671c23249677"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "41c5b58224c212f4b9806f6eb6a701628787ddda8a7b6da2f730bfac46329101"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c503cdccda9e44924b34d7632cd756d3a63a3366d7ee5f6d484ce80228e14858"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "03bfd1daa952ac662752f2836499e58d81df22e2e91d8419c7dea703df366b08"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7966deba2ad8f6aef44cb5ba49aaf7179a575d745693ef27b8ebf0a5c50027c4"
    sha256 cellar: :any,                 x86_64_linux:      "72c6aa7020683fb4d26f95977f7c971bc10539f402febe112ea89e5a21c0d962"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/yonahd/kor/pkg/utils.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"kor", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kor version")

    (testpath/"mock-kubeconfig").write <<~YAML
      apiVersion: v1
      clusters:
        - cluster:
            server: https://mock-server:6443
          name: mock-server:6443
      contexts:
        - context:
            cluster: mock-server:6443
            namespace: default
            user: mockUser/mock-server:6443
          name: default/mock-server:6443/mockUser
      current-context: default/mock-server:6443/mockUser
      kind: Config
      preferences: {}
      users:
        - name: kube:admin/mock-server:6443
          user:
            token: sha256~QTYGVumELfyzLS9H9gOiDhVA2B1VnlsNaRsiztOnae0
    YAML

    out = shell_output("#{bin}/kor all -k #{testpath}/mock-kubeconfig 2>&1", 1)
    assert_match "Failed to retrieve namespaces: Get \"https://mock-server:6443/api/v1/namespaces\"", out
  end
end
