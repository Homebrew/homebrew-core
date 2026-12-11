class Crossplane < Formula
  desc "Build control planes without needing to write code"
  homepage "https://github.com/crossplane/cli"
  url "https://github.com/crossplane/cli/archive/refs/tags/v2.5.1.tar.gz"
  sha256 "a6d3f18aa8dac4895ba1db6b3ad576f8550259404b0b1287f7f2d284ca9f90e5"
  license "Apache-2.0"
  head "https://github.com/crossplane/cli.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "28ca6d6b48c42bde95f38fd0c044dc1ea5a0f5a3221e09f8cc8b440d5708d5ee"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "60d16367267af233987cda679d07fa83d94cea41ed8a2055a24d567c1b1a888b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ce0ce2709f2da31da26fa7ba11f15721fe95992d442c7b49a1781c99298c23e4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "010f70ed4b91d6e79477e838369fa1aacde5cb05fd85a46bf98bc93a74c6e33a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "54e438be74ae1c31c8821697a817d0801c6eaec92ec73ec0b5c1f43d5111d332"
    sha256 cellar: :any,                 x86_64_linux:      "3fd8119280f7026170491a476cae4637bc002298c3d849df94455a1a49a96219"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/crossplane/crossplane-runtime/v#{version.major}/pkg/version.version=v#{version}]
    system "go", "build", *std_go_args(ldflags:), "./cmd/crossplane"
  end

  test do
    assert_match "Client Version: v#{version}", shell_output("#{bin}/crossplane version --client")

    (testpath/"composition.yaml").write <<~YAML
      apiVersion: apiextensions.crossplane.io/v1
      kind: Composition
      metadata:
        name: example
      spec:
        compositeTypeRef:
          apiVersion: example.org/v1alpha1
          kind: XExample
        mode: Pipeline
        pipeline:
          - step: example
            functionRef:
              name: example-function
    YAML

    output = shell_output("#{bin}/crossplane composition convert composition-environment " \
                          "composition.yaml -o converted.yaml 2>&1")
    assert_match "No changes needed", output
  end
end
