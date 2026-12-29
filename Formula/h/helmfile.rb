class Helmfile < Formula
  desc "Deploy Kubernetes Helm Charts"
  homepage "https://github.com/helmfile/helmfile"
  url "https://github.com/helmfile/helmfile/archive/refs/tags/v1.10.0.tar.gz"
  sha256 "ed52ba1d9e9542569814378d6b3252af6255dddb1599c205be2a759c3d98f7d6"
  license "MIT"
  version_scheme 1
  head "https://github.com/helmfile/helmfile.git", branch: "main"

  bottle do
    manifest_sha256 "21bdcbaf52dea26e9cd8145daa684f191165ef46094865ac5fa5880b7d94ad5b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "aba710ce36690d91a26721c6885722ea5644dbbf6d6ee75a59b31456ba87ca47"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b8ccc8e339ff70cb2152700c5db0003b31d92a5466dfb35ed4932b5b9a8bcbbd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4f4bfd233b228cd704af29422904b4c752a48a8f6e9d9db9a2c67b12413d6385"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "dd1b806aa6828cf77d7c870c42737127d32e7a4ee67c69a82e68b1df80c61df2"
    sha256 cellar: :any,                 x86_64_linux:      "752fa018cff19ef1f5e9ba816522b3737467f0c39a5b14fa6b2568281f01ddde"
  end

  depends_on "go" => :build
  depends_on "helm"

  # `test do` block adds a helm chart repository
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X go.szostok.io/version.version=v#{version}
      -X go.szostok.io/version.buildDate=#{time.iso8601}
      -X go.szostok.io/version.commit="brew"
      -X go.szostok.io/version.commitDate=#{time.iso8601}
      -X go.szostok.io/version.dirtyBuild=false
    ]
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"helmfile", shell_parameter_format: :cobra)
  end

  test do
    (testpath/"helmfile.yaml").write <<~YAML
      repositories:
      - name: stable
        url: https://charts.helm.sh/stable

      releases:
      - name: vault            # name of this release
        namespace: vault       # target namespace
        createNamespace: true  # helm 3.2+ automatically create release namespace (default true)
        labels:                # Arbitrary key value pairs for filtering releases
          foo: bar
        chart: stable/vault    # the chart being installed to create this release, referenced by `repository/chart` syntax
        version: ~1.24.1       # the semver of the chart. range constraint is supported
    YAML
    system "helm", "create", "foo"
    output = "Adding repo stable https://charts.helm.sh/stable"
    assert_match output, shell_output("#{bin}/helmfile -f helmfile.yaml repos 2>&1")
    assert_match version.to_s, shell_output("#{bin}/helmfile -v")
  end
end
