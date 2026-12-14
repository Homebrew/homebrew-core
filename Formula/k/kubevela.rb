class Kubevela < Formula
  desc "Application Platform based on Kubernetes and Open Application Model"
  homepage "https://kubevela.io"
  url "https://github.com/kubevela/kubevela.git",
      tag:      "v1.12.0",
      revision: "f922d57910adbcdb26c9bdb4fc8faae0ea6ae5af"
  license "Apache-2.0"
  head "https://github.com/kubevela/kubevela.git", branch: "master"

  bottle do
    manifest_sha256 "7d4a32f89c8781f3f14ecd5fbfe7bfacca2b420038534d861349e710cb5472e3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "605fceff6ecd208e902c3f304f9437d845173ff75c59255907dba5304d7bfaf8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "605fceff6ecd208e902c3f304f9437d845173ff75c59255907dba5304d7bfaf8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "605fceff6ecd208e902c3f304f9437d845173ff75c59255907dba5304d7bfaf8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a99a9ca2b9630386a59f678ecbdeafb2d2763ee7c464b04e9407d22abdb58d0c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "c73ce61edf1f28bfd1f459179c1d536767715e23ccdf900da7b0a1b74ea3b5dc"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    ldflags = %W[
      -X github.com/oam-dev/kubevela/version.VelaVersion=#{version}
      -X github.com/oam-dev/kubevela/version.GitRevision=#{Utils.git_head}
    ]

    system "go", "build", *std_go_args(output: bin/"vela", ldflags:), "./references/cmd/cli"

    generate_completions_from_executable(bin/"vela", "completion", shells: [:bash, :zsh])
  end

  test do
    # Should error out as vela up need kubeconfig
    status_output = shell_output("#{bin}/vela up 2>&1", 1)
    assert_match "error: either app name or file should be set", status_output

    (testpath/"kube-config").write <<~YAML
      apiVersion: v1
      clusters:
      - cluster:
          certificate-authority-data: test
          server: http://127.0.0.1:8080
        name: test
      contexts:
      - context:
          cluster: test
          user: test
        name: test
      current-context: test
      kind: Config
      preferences: {}
      users:
      - name: test
        user:
          token: test
    YAML

    ENV["KUBECONFIG"] = testpath/"kube-config"
    version_output = shell_output("#{bin}/vela version 2>&1")
    assert_match "Version: #{version}", version_output
  end
end
