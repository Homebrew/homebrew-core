class Kubecm < Formula
  desc "KubeConfig Manager"
  homepage "https://kubecm.cloud"
  url "https://github.com/sunny0826/kubecm/archive/refs/tags/v0.36.5.tar.gz"
  sha256 "6f0c36255bf03011e627661105c1ac59fb94dfbfe99828f5413cf7174ef036d1"
  license "Apache-2.0"
  head "https://github.com/sunny0826/kubecm.git", branch: "master"

  bottle do
    manifest_sha256 "d2e20455e6a122e9e37a82331cc47dc5e5ddf2162afb63386c47ed76debf0e98"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2697dfb2882630eaaea6299459c68356076bfe6039add61a2e6522b410e2fa2b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2697dfb2882630eaaea6299459c68356076bfe6039add61a2e6522b410e2fa2b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2697dfb2882630eaaea6299459c68356076bfe6039add61a2e6522b410e2fa2b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "229f81c621c97838b02fa1808604922f994e27c24f4628a6b6e83b27f5749bc0"
    sha256 cellar: :any,                 x86_64_linux:      "8122672092a7779b3bc5a1af87340327073a8ede4072dbf627a5d2ccb39815a2"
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
