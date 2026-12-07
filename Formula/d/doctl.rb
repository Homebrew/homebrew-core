class Doctl < Formula
  desc "Command-line tool for DigitalOcean"
  homepage "https://docs.digitalocean.com/reference/doctl/"
  url "https://github.com/digitalocean/doctl/archive/refs/tags/v2.15.0.tar.gz"
  sha256 "ddbbc80081711a5fb72e8375dead0e183b01836c820594e97135ca451b102f18"
  license "Apache-2.0"
  head "https://github.com/digitalocean/doctl.git", branch: "main"

  bottle do
    manifest_sha256 "eee28f176a55962b2607993e3c40aea2748b18477377ce2e9102b7409ed4eecf"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "160bf967b517ff6c9459c00779fb35774f72557abfbd986ec5d9b7e5c3f1d748"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "160bf967b517ff6c9459c00779fb35774f72557abfbd986ec5d9b7e5c3f1d748"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "160bf967b517ff6c9459c00779fb35774f72557abfbd986ec5d9b7e5c3f1d748"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "def8e7818e0d7d205fb50ad066e8ad53af1a4c3f07acee3530c5daa414b05fde"
    sha256 cellar: :any,                 x86_64_linux:      "c304b250b2819d88cdeb545b9c0afb5af59d61aecfc330e0dd6592fe8821db6d"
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
