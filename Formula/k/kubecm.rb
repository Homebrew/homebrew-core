class Kubecm < Formula
  desc "KubeConfig Manager"
  homepage "https://kubecm.cloud"
  url "https://github.com/sunny0826/kubecm/archive/refs/tags/v0.36.2.tar.gz"
  sha256 "c4d2dcf6b5f40a4dc2442f54d1b7613871edfcddca0de0a71bad044904277f76"
  license "Apache-2.0"
  head "https://github.com/sunny0826/kubecm.git", branch: "master"

  bottle do
    manifest_sha256 "3d31f1853bbe5e44d23541be396d9119d9226d6e4dd15355663baf60bf5d5187"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0aa8f74345c8772e9203ece1b62d2ccba62b6aee60cbd225902d60aec71403c4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0aa8f74345c8772e9203ece1b62d2ccba62b6aee60cbd225902d60aec71403c4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0aa8f74345c8772e9203ece1b62d2ccba62b6aee60cbd225902d60aec71403c4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fd9a8c6427485a1ecdc16ac4e110a4a5cd9568d6784bc855778abf1fb776cb00"
    sha256 cellar: :any,                 x86_64_linux:      "db0fac06f840de7cf5215a9fff38487b2c89916bf02f08120d3731537d45fcc8"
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
