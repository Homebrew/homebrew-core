class Kubecm < Formula
  desc "KubeConfig Manager"
  homepage "https://kubecm.cloud"
  url "https://github.com/sunny0826/kubecm/archive/refs/tags/v0.36.1.tar.gz"
  sha256 "49647814efd10e35f061e53a0d254c93c5aa32d67f893afa88e83ee9624304c4"
  license "Apache-2.0"
  head "https://github.com/sunny0826/kubecm.git", branch: "master"

  bottle do
    manifest_sha256 "e2c6e6dfa4d29c1bf304ff1f175dd060969ed74df7ab31de8ff8f76e84f3296a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3366986bb555b0e6e7d66ba6729ab3fb1ff5ace97158985e297a558c507d69e4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3366986bb555b0e6e7d66ba6729ab3fb1ff5ace97158985e297a558c507d69e4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3366986bb555b0e6e7d66ba6729ab3fb1ff5ace97158985e297a558c507d69e4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "17bbf78aab77e6281d1579e9f2c5b9877b07002bdf3bf4dd93697519dacbe439"
    sha256 cellar: :any,                 x86_64_linux:      "3abb2005d4c9046e245e9297fc38813a693a971afcaceaba73df2985eb1acc5f"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/sunny0826/kubecm/version.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"kubecm", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kubecm version")
    # Should error out as switch context need kubeconfig
    assert_match "Error: open", shell_output("#{bin}/kubecm switch 2>&1", 1)
  end
end
