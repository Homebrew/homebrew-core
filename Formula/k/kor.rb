class Kor < Formula
  desc "CLI tool to discover unused Kubernetes resources"
  homepage "https://github.com/yonahd/kor"
  url "https://github.com/yonahd/kor/archive/refs/tags/v0.8.2.tar.gz"
  sha256 "d8ae1c0da6c8fb34f7f7675a5188f436c835bfd35633966669fb9760fe29b3a6"
  license "MIT"
  head "https://github.com/yonahd/kor.git", branch: "main"

  bottle do
    manifest_sha256 "8020ce1aab20d9ff66df8fdbc76eb29284add675553bde7d6ce2b51feea6a2ba"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "badf909ef16b34b4810c0b7cff8cc18c1a734b25760dcbf65187fbf036c240c1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cd1b182bb1366faca6f0aa5b9696935a215dbdfd1793a4888b4bd4c75540a7ae"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f7c5f9bba5ddee14d65588f25173f531ba8c4cfec957cccc362540d178e834c6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "878ba26318c79977ebc3d5f00f18f5e6ae4ad5673bf6d68a20eafd1d3ddce52b"
    sha256 cellar: :any,                 x86_64_linux:      "e4de31dd433b03341a3545d0fcd9ced785150538631799f74037400fafc7e298"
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
