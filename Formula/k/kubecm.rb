class Kubecm < Formula
  desc "KubeConfig Manager"
  homepage "https://kubecm.cloud"
  url "https://github.com/sunny0826/kubecm/archive/refs/tags/v0.36.4.tar.gz"
  sha256 "ef7cb618bfbca821b91e58c59f4a6ad1d62726eb3153d0322a7257e5165dcbf0"
  license "Apache-2.0"
  head "https://github.com/sunny0826/kubecm.git", branch: "master"

  bottle do
    manifest_sha256 "98672809d9f85086c64f43cafbd2e0481763f60e7d3ead61d0eb14403ee84d92"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9788348e4c80db89d365bbb405d7752c3584929e901c5859717c887d84352944"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9788348e4c80db89d365bbb405d7752c3584929e901c5859717c887d84352944"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9788348e4c80db89d365bbb405d7752c3584929e901c5859717c887d84352944"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a2bfc1e4c48531d2c7d705eb43a022407f8a0dfe498be93f0906079b3fb4f4a7"
    sha256 cellar: :any,                 x86_64_linux:      "717e4df3b17aea8aec8f0107acaf567625f8861ce46db0a5d50aa3ead431b979"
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
