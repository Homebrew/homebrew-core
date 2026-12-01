class Doctl < Formula
  desc "Command-line tool for DigitalOcean"
  homepage "https://docs.digitalocean.com/reference/doctl/"
  url "https://github.com/digitalocean/doctl/archive/refs/tags/v2.12.1.tar.gz"
  sha256 "8b8b6cda6dea16cb9de25d6fd2a0e1b1e90b9ab46da7e5aa946e2081d2b0fad9"
  license "Apache-2.0"
  head "https://github.com/digitalocean/doctl.git", branch: "main"

  bottle do
    manifest_sha256 "7bd4d53ee1d8e9320002db047b771c1e5ccc6df7b29743ba56d99901a9f10604"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8ecc9d3941c9d2a2fb4405a696f58bb87884198d3d9679e823574ec71b76b33c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8ecc9d3941c9d2a2fb4405a696f58bb87884198d3d9679e823574ec71b76b33c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8ecc9d3941c9d2a2fb4405a696f58bb87884198d3d9679e823574ec71b76b33c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bc62803971029729120c4e400e63b5fbd7e91ea2021b8390105846a002d07a32"
    sha256 cellar: :any,                 x86_64_linux:      "7260fa90c17f0058b9531c34ca1d7645f9116cbbf87bc0db632bf764b95c6f13"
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
