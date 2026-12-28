class Cyphernetes < Formula
  desc "Kubernetes Query Language"
  homepage "https://cyphernet.es"
  url "https://github.com/AvitalTamir/cyphernetes/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "fe389e252e5167d1760785dd2760829c176b5d9c02119f85616d1259371bfb99"
  license "Apache-2.0"
  head "https://github.com/AvitalTamir/cyphernetes.git", branch: "main"

  bottle do
    manifest_sha256 "d0894829e513cb07aa9313e0217ccb2633970300c7137decce6ca1e497932521"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d95cd6120928ddbf996439da71306a074f287b20b0aa36435084b7a6f169cce5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d95cd6120928ddbf996439da71306a074f287b20b0aa36435084b7a6f169cce5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d95cd6120928ddbf996439da71306a074f287b20b0aa36435084b7a6f169cce5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c581c94c87da0292e85dcbf4ce69d64c8a3bfbd3a453fac769bbd22058fd252b"
    sha256 cellar: :any,                 x86_64_linux:      "770dd79c7bbc922d8330ccb231f12c57b96a966e308f0623c6e0924c9107dd17"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
    # downloads and runs `controller-gen` and `kustomize` to generate embedded manifests
    system "make", "operator-manifests"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.Version=#{version}"), "./cmd/cyphernetes"

    generate_completions_from_executable(bin/"cyphernetes", shell_parameter_format: :cobra)
  end

  test do
    output = shell_output("#{bin}/cyphernetes query 'MATCH (d:Deployment)->(s:Service) RETURN d' 2>&1", 1)
    assert_match("Error: creating provider: failed to create config: invalid configuration", output)

    assert_match version.to_s, shell_output("#{bin}/cyphernetes version")
  end
end
