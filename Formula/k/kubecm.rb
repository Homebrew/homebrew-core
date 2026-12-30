class Kubecm < Formula
  desc "KubeConfig Manager"
  homepage "https://kubecm.cloud"
  url "https://github.com/sunny0826/kubecm/archive/refs/tags/v0.36.3.tar.gz"
  sha256 "c1aab78d88d209d0cfe08035f1b21103eec29680ab88cd30402a76ebc8a336df"
  license "Apache-2.0"
  head "https://github.com/sunny0826/kubecm.git", branch: "master"

  bottle do
    manifest_sha256 "85f527aec712c2db6f454c3329abcdc7741b3b892e8616137803e201e0749087"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ba5dd9fc2d8638f63015e221c1662405d3d38e781a601056df10bdb6c854e6fe"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ba5dd9fc2d8638f63015e221c1662405d3d38e781a601056df10bdb6c854e6fe"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ba5dd9fc2d8638f63015e221c1662405d3d38e781a601056df10bdb6c854e6fe"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c77ce9843afd6661e00526193b90c30284567ccc9f9db5e254368a91c0768241"
    sha256 cellar: :any,                 x86_64_linux:      "2162d42bfb68dd043b0f18cffc54660d5ba523c0e0d5ce5d7affbd96963b4ce2"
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
