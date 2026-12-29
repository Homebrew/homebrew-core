class Kor < Formula
  desc "CLI tool to discover unused Kubernetes resources"
  homepage "https://github.com/yonahd/kor"
  url "https://github.com/yonahd/kor/archive/refs/tags/v0.8.1.tar.gz"
  sha256 "d4771dd677cd0a270291c98824ae7dd65995ccfaa88bde3b3697ba6c5c623c1b"
  license "MIT"
  head "https://github.com/yonahd/kor.git", branch: "main"

  bottle do
    manifest_sha256 "4c25f00da60314ed3b0ca64a928dd50433847c046275968b9c047857349177cc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d3c387ddbf0f794ee2d9676687004f0bb31cb440ffedc66f6ab10ad9b8ec5c26"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ec0f57ae0226536b6d84c440bfc2852be48cbe05e3f82d4682b57989be957e2b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "deaf2ea8af94f2657b300fd1da2533f28e520afae25e2a989d181894d85aa5d7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e74b7fb956cc0cd1d0cb01e4db63e89e4dd02d862c93b056115213fd0883dc1e"
    sha256 cellar: :any,                 x86_64_linux:      "bdd2fffae945e34e23ecac4d29d1a8482a4ceaba82a194024f39a5e52fa3102f"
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
