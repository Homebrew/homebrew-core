class Pluto < Formula
  desc "CLI tool to help discover deprecated apiVersions in Kubernetes"
  homepage "https://fairwinds.com"
  url "https://github.com/FairwindsOps/pluto/archive/refs/tags/v5.24.7.tar.gz"
  sha256 "bb04e3d7df7869dbe3a51d81ac0ad5b6be646fedb9f1f89776912350aaf57e24"
  license "Apache-2.0"
  head "https://github.com/FairwindsOps/pluto.git", branch: "master"

  bottle do
    manifest_sha256 "ccbf9f791431ca09a38b825c678dc43b65f6d162c99cd91e34d0b0cede933f30"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b46ff39149dd9be98b46528c52f1e00c9ebcb5525f1ba6624c823cd573faf8c1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b46ff39149dd9be98b46528c52f1e00c9ebcb5525f1ba6624c823cd573faf8c1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b46ff39149dd9be98b46528c52f1e00c9ebcb5525f1ba6624c823cd573faf8c1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2142e67896c762be4095b2aa93754422b47bb2c647aba982f67fc8650c444126"
    sha256 cellar: :any,                 x86_64_linux:      "29ed42f0dae888171fd826f21bef8d6163c76fa19cd92256f9199d085f85187b"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser), "cmd/pluto/main.go"

    generate_completions_from_executable(bin/"pluto", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pluto version")
    assert_match "Deployment", shell_output("#{bin}/pluto list-versions")

    (testpath/"deployment.yaml").write <<~YAML
      apiVersion: extensions/v1beta1
      kind: Deployment
      metadata:
        name: homebrew-test
      spec: {}
    YAML
    assert_match "homebrew-test", shell_output("#{bin}/pluto detect deployment.yaml", 3)
  end
end
