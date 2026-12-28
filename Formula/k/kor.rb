class Kor < Formula
  desc "CLI tool to discover unused Kubernetes resources"
  homepage "https://github.com/yonahd/kor"
  url "https://github.com/yonahd/kor/archive/refs/tags/v0.8.0.tar.gz"
  sha256 "6a63c1c97e23398b2ab731a0e7bce1191ebb6430a037c98a15a1f0abdd720679"
  license "MIT"
  head "https://github.com/yonahd/kor.git", branch: "main"

  bottle do
    manifest_sha256 "5801f130b59eecf4a1d68ee24684a6f32b6df39b9dd631d99fe6ac48c7f22adb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "de951069b863b1cb8d161ec22d798a60e2b99bac730b6873f47584023617fb64"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "95fe84953763cb3ac612d9cd8cf4341bd23191d2c2ac6f6f846925693b541ee4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8061d157e77bda70b6d8e994985d0f092c2e9c08c36b07fc5a311b9553264f92"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "88084f7dcb507c97d0d182f298160648b8fae80b044705a971be6184f17cb71c"
    sha256 cellar: :any,                 x86_64_linux:      "981d585bb24d3a70d8ad380704d8438bd9a776291ea224cab84da77b8b8f19a8"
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
