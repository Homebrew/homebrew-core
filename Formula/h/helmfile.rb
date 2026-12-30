class Helmfile < Formula
  desc "Deploy Kubernetes Helm Charts"
  homepage "https://github.com/helmfile/helmfile"
  url "https://github.com/helmfile/helmfile/archive/refs/tags/v1.10.0.tar.gz"
  sha256 "ed52ba1d9e9542569814378d6b3252af6255dddb1599c205be2a759c3d98f7d6"
  license "MIT"
  version_scheme 1
  head "https://github.com/helmfile/helmfile.git", branch: "main"

  bottle do
    manifest_sha256 "cae355fab0357e24a3954833641e1fa521d63ec760f17166df0ebcd67516f8f9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "869cb2d936bc32a2ce0a2cbe74dcee6e21709a0c4f2d06cdcb9202897ea81c62"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "def9214f487560ff83828301449feb27c64d9627f17e8a4e44a9e315023a4417"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "19786f472446cfb7ebec8285debee5c048adcd6769aca6ce8afb11c60202b57b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fc067125b4bb22eaaac962b1d32b644af7782d97745f0a387f56ebbcf68c2cac"
    sha256 cellar: :any,                 x86_64_linux:      "c2fcc9a79daf5be86acc0114bc661cb6d0bd9dc7d0a09e6068b532eceb47e4dc"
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
