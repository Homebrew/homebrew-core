class Openfga < Formula
  desc "High performance and flexible authorization/permission engine"
  homepage "https://openfga.dev/"
  url "https://github.com/openfga/openfga/archive/refs/tags/v1.23.1.tar.gz"
  sha256 "269340955d60fc18a8d6f0fb0cc5bc49d0d72b35ee3ea65044dee1301eed3719"
  license "Apache-2.0"
  head "https://github.com/openfga/openfga.git", branch: "main"

  bottle do
    manifest_sha256 "9f913c191be88bcd088cb6f3b1940666066e80fb6f3e1b4491b69ee2d95bcb66"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8f258da7fdcc691c3d18453b99e1616bb036fec616b21415f377cf0fa9248ca4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6b6dd2a97d478e6121e9a81cfc350e472618cd2559e3c31e1f0c6514bac3cd25"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ac1ffcea2a4fa7b9bc3aa034edaf3afc0d13d4203dc31d26ced947946fe5681e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4a9030acd82d0f355130b0884ec250a1c33c63b01f70a288ab91b81a4f2a5998"
    sha256 cellar: :any,                 x86_64_linux:      "45cd18d1c7c32d69a075033501222e114fa1bd34378f21a9af5484b125268926"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/openfga/openfga/internal/build.Version=#{version}
      -X github.com/openfga/openfga/internal/build.Commit=#{tap.user}
      -X github.com/openfga/openfga/internal/build.Date=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/openfga"

    generate_completions_from_executable(bin/"openfga", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/openfga version 2>&1")

    port = free_port
    with_test_process(bin/"openfga", "run", "--playground-enabled", "--playground-port", port.to_s) do
      sleep 3
      output = shell_output("curl -s http://localhost:#{port}/playground")
      assert_match "title=\"Embedded Playground\"", output
    end
  end
end
