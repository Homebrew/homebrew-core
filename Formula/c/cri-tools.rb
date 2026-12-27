class CriTools < Formula
  desc "CLI and validation tools for Kubelet Container Runtime Interface (CRI)"
  homepage "https://github.com/kubernetes-sigs/cri-tools"
  url "https://github.com/kubernetes-sigs/cri-tools/archive/refs/tags/v1.38.0.tar.gz"
  sha256 "5ade7257a6fdb2f6b46fa2af3fc087059eb37f07dd62facebc7a8d62ac10e96a"
  license "Apache-2.0"
  head "https://github.com/kubernetes-sigs/cri-tools.git", branch: "master"

  bottle do
    manifest_sha256 "d1c86d6313740012184139d5537d359195c30f7921a591106bbe8ad603c52f29"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "767367cf44a6313392b4f411ed8d9169992f5376422c64fd6651c956b06ab4e5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "767367cf44a6313392b4f411ed8d9169992f5376422c64fd6651c956b06ab4e5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "767367cf44a6313392b4f411ed8d9169992f5376422c64fd6651c956b06ab4e5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1023f1f39f59f37595148138ad560014976455e754f437120016ff8d2fba54d1"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "4c9bb01d315e3f1f176bd20ffb6bbc31995613d2cf51450062744a7948cd2c15"
  end

  depends_on "go" => :build

  deny_network_access!

  def install
    ENV["BINDIR"] = bin

    if build.head?
      system "make", "install"
    else
      system "make", "install", "VERSION=#{version}"
    end

    generate_completions_from_executable(bin/"crictl", "completion")
  end

  test do
    crictl_output = shell_output(
      "#{bin}/crictl --runtime-endpoint unix:///var/run/nonexistent.sock --timeout 10ms info 2>&1", 1
    )
    error = "transport: Error while dialing: dial unix /var/run/nonexistent.sock: connect: no such file or directory"
    assert_match error, crictl_output

    critest_output = shell_output("#{bin}/critest --ginkgo.dryRun 2>&1")
    assert_match "PASS", critest_output
  end
end
