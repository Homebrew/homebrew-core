class Talosctl < Formula
  desc "CLI for out-of-band management of Kubernetes nodes created by Talos"
  homepage "https://www.talos.dev/"
  url "https://github.com/siderolabs/talos/archive/refs/tags/v1.14.8.tar.gz"
  sha256 "f825827fec827cc35b6b3ddb3d2b99dbaf3c735078c772b9497d40d6d825a695"
  license "MPL-2.0"
  head "https://github.com/siderolabs/talos.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "193747b221c0305bd270164ba0f8913abcda05ffc083698b94484c4e31f873a7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c9fcafed9ae44ed05e4740fd32825293d38438eaeac3775d3442af69ce4e45e8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "49856c0effb60e9136ece8ff9cf115906b1d5e5209cd1d419956dd71a6131959"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "56f8f0c4d300e0c3bc31446034ef0fd409eb9f1eec81a2178666f6d03b8d2731"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fb04777c12be31aa96ba9dbf49bfd06db4a0d10d6fc8b5cdf19879a9051f7491"
    sha256 cellar: :any,                 x86_64_linux:      "a600f8628fe3223449063a865003de4dbcae4077d0aaa0731bc39c4002febffa"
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
