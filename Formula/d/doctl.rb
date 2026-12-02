class Doctl < Formula
  desc "Command-line tool for DigitalOcean"
  homepage "https://docs.digitalocean.com/reference/doctl/"
  url "https://github.com/digitalocean/doctl/archive/refs/tags/v2.12.2.tar.gz"
  sha256 "1f9aaeb1ce664caace0f644636362215d0b4975f7eb6c4611ee61847a9ea7613"
  license "Apache-2.0"
  head "https://github.com/digitalocean/doctl.git", branch: "main"

  bottle do
    manifest_sha256 "146064546da4d958e0764d1ca54802d2d8d005ac9acfb157f0fdc73c5f190b5c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "350826380fcd464fd4796a5febd9bc74c1d929ae3a4044b5035476e39119aca1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "350826380fcd464fd4796a5febd9bc74c1d929ae3a4044b5035476e39119aca1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "350826380fcd464fd4796a5febd9bc74c1d929ae3a4044b5035476e39119aca1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cb643b906a6935ca30f913c78dd3619702d48ec0e45b8595ed8bf6979dd1a961"
    sha256 cellar: :any,                 x86_64_linux:      "8c40f9cdf5149a1f1a2c43e40778d3bd4dbb5e259a6509df5a4e2e5011eeef18"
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
