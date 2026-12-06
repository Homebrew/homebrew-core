class Helmfile < Formula
  desc "Deploy Kubernetes Helm Charts"
  homepage "https://github.com/helmfile/helmfile"
  url "https://github.com/helmfile/helmfile/archive/refs/tags/v1.8.7.tar.gz"
  sha256 "8aa4c73f64b791857fa41070627eba520439d4708128590acc43b472cad5957a"
  license "MIT"
  version_scheme 1
  head "https://github.com/helmfile/helmfile.git", branch: "main"

  bottle do
    manifest_sha256 "36acda66502d4c9c991ed22edb9b37ee8e1a8285572635dd64f98cd20836c960"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "824cfaaed5cef62d9690bfebc200c2b4dcd139c64a25c977a2fa0a1e50275b4e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "babdd2b89d92a80d3f346172b056400863633358d3ccaf0853c26247603bc18a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e810cc9eb517d33293b5eb969a5dca1c839fb427630d0f57dfbce8ab409c939c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "763fc093cc11fd3ecb8689287d648f4641b6ca0af970c8dddc5e75e85729af42"
    sha256 cellar: :any,                 x86_64_linux:      "a19b9325d10d3add603699dcf1f94e5c060c31f632de9fa1c324539cb127aa78"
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
