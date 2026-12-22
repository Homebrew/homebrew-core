class Talosctl < Formula
  desc "CLI for out-of-band management of Kubernetes nodes created by Talos"
  homepage "https://www.talos.dev/"
  url "https://github.com/siderolabs/talos/archive/refs/tags/v1.14.9.tar.gz"
  sha256 "889dde38a8756ba035614a3aba468ec4b00a6684a020e6c6e96cbc9f3c1feb30"
  license "MPL-2.0"
  head "https://github.com/siderolabs/talos.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "19fa823538ebab7dafa058ca951955d5dbe390ff6ee26cbc678a059c7594446f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6161dd3c2691d52bcd92cdd0276799917648716920fb9d1e05ba69a339e0218d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e5192325b6790668b3db551e5ba0e686c17466c842157289b33b9a27eecbe8b0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fd9d37931f28e56249a29852b290716c90b71e591bc926f20636732001d3de26"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b0b1b3dfe862f3732ec7adcd05e44ae46581f29b4ecbdb3c1f17a1af3f2e7c2c"
    sha256 cellar: :any,                 x86_64_linux:      "345232706f4971cbfd7dfa3a36feba78baa59b4efcc2d08da90dfa3f68162e51"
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
