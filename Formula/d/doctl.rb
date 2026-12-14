class Doctl < Formula
  desc "Command-line tool for DigitalOcean"
  homepage "https://docs.digitalocean.com/reference/doctl/"
  url "https://github.com/digitalocean/doctl/archive/refs/tags/v2.18.0.tar.gz"
  sha256 "ab4598f170c3979e08fc1143979a6ba6a0c78b70d6bcd23a6eaa3b4fc7e064a2"
  license "Apache-2.0"
  head "https://github.com/digitalocean/doctl.git", branch: "main"

  bottle do
    manifest_sha256 "85978a1e73a3283cf463a7dad9612cab49322b4ab91a3401f826b4995666a2e4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d4ca2207682bc1edf4fae2a9f77fd3b964d44e41a9f17e34588f662d714db5cf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d4ca2207682bc1edf4fae2a9f77fd3b964d44e41a9f17e34588f662d714db5cf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d4ca2207682bc1edf4fae2a9f77fd3b964d44e41a9f17e34588f662d714db5cf"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "819d790ae852e5dc86f52de60f44a1c6d7071af223b3e135950843b5a017f1c9"
    sha256 cellar: :any,                 x86_64_linux:      "43972e8f847c5f52af8d56867a490eee7a0fda711aee2ec3514d664abc20e549"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/digitalocean/doctl.Major=#{version.major}
      -X github.com/digitalocean/doctl.Minor=#{version.minor}
      -X github.com/digitalocean/doctl.Patch=#{version.patch}
      -X github.com/digitalocean/doctl.Label=release
    ]

    system "go", "build", *std_go_args(ldflags:), "./cmd/doctl"

    generate_completions_from_executable(bin/"doctl", shell_parameter_format: :cobra)
  end

  test do
    assert_match "doctl version #{version}-release", shell_output("#{bin}/doctl version")
  end
end
