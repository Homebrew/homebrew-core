class Testkube < Formula
  desc "Kubernetes-native framework for test definition and execution"
  homepage "https://testkube.io"
  url "https://github.com/kubeshop/testkube/archive/refs/tags/2.17.0.tar.gz"
  sha256 "286c09339665dbc5ce968e5bd7ed03a3811a24636e48a3cf6ed380f159353cf2"
  license "MIT"
  head "https://github.com/kubeshop/testkube.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "898a8633a572b5aa8156b1f85ad6b9598b0b08f765eef8ddb8af902db79c1ea1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "97c816683c0cad7b9870db472efc4973eaccbc414b7c3affb090b7dc0bb9c8c5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0c80ab85ead3b97255dfb71ce5bc2f9514704f9d54b562f018cb0af0c78240f0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c8e7bace7383704964ac0eddfdbc54859514da24c8fe5cabb6fcfda3d9a8e4b4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8f676a1fedf72fd7a715818025f5790d802b38680785be1fcb5833eb58653dc3"
    sha256 cellar: :any,                 x86_64_linux:      "5fa15bc800d3fa9652054295e2be9e4cd5c0b6ba49f40cc3f9a71d788d001afa"
  end

  depends_on "go" => :build
  depends_on "helm"
  depends_on "kubernetes-cli"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version} -X main.builtBy=#{tap.user}"

    system "go", "build", *std_go_args(ldflags:, output: bin/"kubectl-testkube"), "./cmd/kubectl-testkube"
    bin.install_symlink "kubectl-testkube" => "testkube"

    generate_completions_from_executable(bin/"kubectl-testkube", shell_parameter_format: :cobra)
  end

  test do
    output = shell_output("#{bin}/kubectl-testkube get testworkflow 2>&1", 1)
    assert_match("no configuration has been provided", output)

    output = shell_output("#{bin}/kubectl-testkube help")
    assert_match("Testkube entrypoint for kubectl plugin", output)
  end
end
