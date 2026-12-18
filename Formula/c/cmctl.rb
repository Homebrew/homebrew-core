class Cmctl < Formula
  desc "Command-line tool to manage cert-manager"
  homepage "https://cert-manager.io"
  url "https://github.com/cert-manager/cmctl/archive/refs/tags/v2.7.0.tar.gz"
  sha256 "b2dca0f342428107b448f5005bc7c914d83a655a533407e3e423c235c962e49b"
  license "Apache-2.0"
  head "https://github.com/cert-manager/cmctl.git", branch: "main"

  bottle do
    manifest_sha256 "4c16ffe3ffb8535ec8bd13590f1009008886319a7eb1d5b969dcaaf77a5a6bac"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a9b7fa07dfefb8a59d35ad4970e25bae5abb62bee8ee49a4cd73491e7f5d803f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "234c4698d6fdf575e5d2e92b9badab7ce79d5ea50464176e1aaa1c66508af304"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e09bf2e38b18061297e0ec80ee115067a8671519866eb525818d5764241a35f4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e724190534d383fd19e91fbab89dc272719e91adf00b5b9cd2b2e1999bdd3ada"
    sha256 cellar: :any,                 x86_64_linux:      "dcf188d27388ca478afae7847d7b411e36ada6090217c8b2e0b7df2b51206ffb"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    project = "github.com/cert-manager/cmctl/v2"
    ldflags = %W[
      -X #{project}/pkg/build.name=cmctl
      -X #{project}/pkg/build/commands.registerCompletion=true
      -X github.com/cert-manager/cert-manager/pkg/util.AppVersion=v#{version}
      -X github.com/cert-manager/cert-manager/pkg/util.AppGitCommit=#{tap.user}
    ]

    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"cmctl", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/cmctl version --client")
    # The binary name ("cmctl") is templated into the help text at build time, so we verify that it is
    assert_match "cmctl", shell_output("#{bin}/cmctl help")
    # We can't make a Kubernetes cluster in test, so we check that when we use a remote command
    # we find the error about connecting
    assert_match "error: error finding the scope of the object", shell_output("#{bin}/cmctl check api 2>&1", 1)
    # The convert command *can* be tested locally.
    (testpath/"cert.yaml").write <<~YAML
      apiVersion: cert-manager.io/v1beta1
      kind: Certificate
      metadata:
        name: test-certificate
      spec:
        secretName: test
        issuerRef:
          name: test-issuer
          kind: Issuer
        commonName: example.com
    YAML

    expected_output = <<~YAML
      apiVersion: cert-manager.io/v1
      kind: Certificate
      metadata:
        name: test-certificate
      spec:
        commonName: example.com
        issuerRef:
          kind: Issuer
          name: test-issuer
        secretName: test
      status: {}
    YAML

    assert_equal expected_output, shell_output("#{bin}/cmctl convert -f cert.yaml")
  end
end
