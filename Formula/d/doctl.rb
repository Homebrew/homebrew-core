class Doctl < Formula
  desc "Command-line tool for DigitalOcean"
  homepage "https://docs.digitalocean.com/reference/doctl/"
  url "https://github.com/digitalocean/doctl/archive/refs/tags/v2.15.1.tar.gz"
  sha256 "c941e42f3efe085024c662334daed9d3c4acb69b6f9c19927e950c31d2391c60"
  license "Apache-2.0"
  head "https://github.com/digitalocean/doctl.git", branch: "main"

  bottle do
    manifest_sha256 "da88a6ae46614de42cbbae8cf11e170ccd0bbee06a86616c8b14353b79bce8e2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "79b7053fc1a489aea4eb621da45c6a46463e7a0143d8eff805100bc9e667a83a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "79b7053fc1a489aea4eb621da45c6a46463e7a0143d8eff805100bc9e667a83a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "79b7053fc1a489aea4eb621da45c6a46463e7a0143d8eff805100bc9e667a83a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "159b570651664cfb5b3bf821787e467f2a5bbf7340e666f2dbc06af8238bda78"
    sha256 cellar: :any,                 x86_64_linux:      "ffe9e7799044cbea77e009a7f6cfd5f374e646eacb769cbbd1520338c5450331"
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
