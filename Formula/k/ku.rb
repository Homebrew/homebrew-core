class Ku < Formula
  desc "Keyboard-driven Kubernetes terminal interface"
  homepage "https://github.com/bjarneo/ku"
  url "https://github.com/bjarneo/ku/archive/refs/tags/v0.15.0.tar.gz"
  sha256 "fab9e53c186b7fb7c0623bcc37395113ec1226040b9a2282c6bf6d4ad578551b"
  license "MIT"
  head "https://github.com/bjarneo/ku.git", branch: "main"

  bottle do
    manifest_sha256 "c4f89dd050d71bf26ee1a2afe10af0a70d5780ff1f498f55f7f5b39726141c46"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b5d1deb9f662e270b13139fb0f081ff5d3f9bcdfad618faaa4a3c09f490deab0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b5d1deb9f662e270b13139fb0f081ff5d3f9bcdfad618faaa4a3c09f490deab0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b5d1deb9f662e270b13139fb0f081ff5d3f9bcdfad618faaa4a3c09f490deab0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "aa0621f9452cc6cf0933a3caf94158440b38dc390e78658eb13754f99bc9ec02"
    sha256 cellar: :any,                 x86_64_linux:      "3d92ee070166fcee9992b870ee2e5a1236553e916ffbfaac227b68ae6c81e71d"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=v#{version}")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ku --version")

    (testpath/"kubeconfig").write("")
    output = shell_output("#{bin}/ku --check --kubeconfig #{testpath}/kubeconfig 2>&1", 1)
    assert_match "kubeconfig is empty or missing", output
  end
end
