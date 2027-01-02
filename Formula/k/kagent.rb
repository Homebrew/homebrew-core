class Kagent < Formula
  desc "Kubernetes native framework for building AI agents"
  homepage "https://kagent.dev"
  url "https://github.com/kagent-dev/kagent/archive/refs/tags/v1.1.1.tar.gz"
  sha256 "8c839ba748983477bd35ecc078f9f17f947288cb362b797f0c65d861ed58a71e"
  license "Apache-2.0"
  revision 1
  head "https://github.com/kagent-dev/kagent.git", branch: "main"

  bottle do
    manifest_sha256 "5e7302ac828f0cde35202cac5b2489c217a2bde66d4d5bd4cba1e1b31f533981"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "617fcebf8518917be243dfc6ea426f6ed6a6821a1d487336720bae3725a05db8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4d2753a65b477b0f88522cb790cb99c69b4976b49df3ce4c2377acc3caeb5ba2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f22715531d628c5e962695f0bf59551e650f712223bc6ca317a7e53d2c7db906"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "554610019a5d355b4472223a337b3fa9819d32cfca3acd691e2ee2f43e242c22"
    sha256 cellar: :any,                 x86_64_linux:      "9144d9729a4647be07c5c8d99b1fb0daca6aa77aa5d04668e3e1102cbf5c8bd8"
  end

  depends_on "go" => :build
  depends_on "kubernetes-cli" => :test

  allow_network_access! :test

  def fetch
    system "go", "mod", "download", "-C", "go"
  end

  def install
    cd "go" do
      # `kagent install` needs the Substrate chart version pinned in go.mod.
      substrate_version = File.read("go.mod")[%r{=> github\.com/kagent-dev/substrate v(\S+)}, 1]

      ldflags = %W[
        -X github.com/kagent-dev/kagent/go/core/internal/version.Version=#{version}
        -X github.com/kagent-dev/kagent/go/core/internal/version.GitCommit=#{tap.user}
        -X github.com/kagent-dev/kagent/go/core/internal/version.BuildDate=#{time.strftime("%Y-%m-%d")}
        -X github.com/kagent-dev/kagent/go/core/internal/version.SubstrateVersion=#{substrate_version}
      ]
      system "go", "build", *std_go_args(ldflags:), "./core/cli/cmd/kagent"
    end

    generate_completions_from_executable(bin/"kagent", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kagent version")

    (testpath/"config.yaml").write <<~YAML
      kagent_url: http://localhost:#{free_port}
      namespace: kagent
      output_format: table
      timeout: 5m0s
    YAML

    assert_match 'unknown field "kagent_url"',
      shell_output("#{bin}/kagent config validate --config config.yaml 2>&1", 1)

    # `install` must know its chart versions before it first calls helm.
    (testpath/"stub/helm").write <<~SH
      #!/bin/sh
      touch "#{testpath}/helm-called"
      exit 1
    SH
    chmod 0755, testpath/"stub/helm"

    with_env(PATH: "#{testpath}/stub:#{ENV["PATH"]}") do
      output = shell_output("#{bin}/kagent install --provider Ollama --dry-run 2>&1", 1)
      refute_match "requires an explicit released version", output
    end
    assert_path_exists testpath/"helm-called"
  end
end
