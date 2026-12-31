class Kor < Formula
  desc "CLI tool to discover unused Kubernetes resources"
  homepage "https://github.com/yonahd/kor"
  url "https://github.com/yonahd/kor/archive/refs/tags/v0.8.3.tar.gz"
  sha256 "3eb5d1e91595a9eff2224114628d826b1ef5aa9ac82978c10f434396c3638851"
  license "MIT"
  head "https://github.com/yonahd/kor.git", branch: "main"

  bottle do
    manifest_sha256 "722801fc440938c97d7b8f3976e242d715271bc99cd8a79d0b259dfaface28f2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d949d2015f4473d2b371383aef48fcca006de1a48a5fb5cca442ac605627bd7d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "76fb56d00319ecd5dccdf036dfa8f57515e1afeadeeefa863e914055681ed21c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5500dd2df89959d80b0b330ea5fadeab502269bd96348c4c16f780e36291b3d8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1bcc7f3f43e86637442745b843170b6f2b6784e71a3c4a5f7cf39476cc28a617"
    sha256 cellar: :any,                 x86_64_linux:      "28fa8561d06e844600358148a13dd31db750fe6c78ed35b4a554f68b9f73637e"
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
