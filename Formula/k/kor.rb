class Kor < Formula
  desc "CLI tool to discover unused Kubernetes resources"
  homepage "https://github.com/yonahd/kor"
  url "https://github.com/yonahd/kor/archive/refs/tags/v0.7.3.tar.gz"
  sha256 "b528bf900ecb0487110e51db2c628987ff30f7557f00afcfc7ab93be2ab8e406"
  license "MIT"
  head "https://github.com/yonahd/kor.git", branch: "main"

  bottle do
    manifest_sha256 "5783c5c669ff7768b94289ebe4237ad0d0a7f095e886d049c5efde7be4e6d051"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "24af353ec0c840c754cd795c70592eb47b0b9501c68ca7cce494cd3a7fcb41cc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ab2b5c25279c05e2c5287cd955156a3d715d0f35fbde440c29b2ba87d7aa3f19"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a15b88efcf9125f95453a9d88afc5a427420a2491285f37cb77fc6b171b8c745"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "331cd4a371ade1edf0a3c4bdd2b8b73418837fe107f9a9c6b4023aec62ff6669"
    sha256 cellar: :any,                 x86_64_linux:      "4692e03dc624afee7546e4f66c5353cc521bc8e820f8063bc553b2b8a0ed04e3"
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
