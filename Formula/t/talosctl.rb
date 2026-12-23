class Talosctl < Formula
  desc "CLI for out-of-band management of Kubernetes nodes created by Talos"
  homepage "https://www.talos.dev/"
  url "https://github.com/siderolabs/talos/archive/refs/tags/v1.15.0.tar.gz"
  sha256 "e46e99c0a0ddb67d4b8de98a67cf6f5fcfd4a194bd457620784d88ee559e4968"
  license "MPL-2.0"
  head "https://github.com/siderolabs/talos.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "75d8fa87c7aeddeb2c918697dae4067f29678725b45018c71bdad7bcbaf0a6e3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "81f802b5a14fd8a10218652022d1b55ca67f046f2cc89826582d8e3b97fdb229"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8fae3f61f48b8fe8a0324aaa1b84386a5b24fd5889fd0238fa35bad4f75a74fe"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c5e484119bbb48d347a145f64586948ff6cddc02fb381a2d0a1687c43b044378"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "817e6bf170dd2691ee5279a38065b5b81ea6d67ef2e402eeaf6fb3d49b181aaf"
    sha256 cellar: :any,                 x86_64_linux:      "b9de11b636140326c6c5c3e69e1b6f20d24f24edde0db2ae1d558c4793dc38dd"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/siderolabs/talos/pkg/machinery/version.Tag=#{version}
      -X github.com/siderolabs/talos/pkg/machinery/version.Built=#{time.iso8601}

    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/talosctl"

    generate_completions_from_executable(bin/"talosctl", shell_parameter_format: :cobra)
  end

  test do
    # version check also failed with `failed to determine endpoints` for server config
    assert_match version.to_s, shell_output("#{bin}/talosctl version 2>&1", 1)

    output = shell_output("#{bin}/talosctl list 2>&1", 1)
    assert_match "failed to determine endpoints", output
  end
end
