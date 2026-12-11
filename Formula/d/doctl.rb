class Doctl < Formula
  desc "Command-line tool for DigitalOcean"
  homepage "https://docs.digitalocean.com/reference/doctl/"
  url "https://github.com/digitalocean/doctl/archive/refs/tags/v2.17.0.tar.gz"
  sha256 "23635f5a9840f8d4bdad1246bfc48373ac3c038526450ef46e00edfae4f7c3ee"
  license "Apache-2.0"
  head "https://github.com/digitalocean/doctl.git", branch: "main"

  bottle do
    manifest_sha256 "1b226bc55bbcf8614c5b2b60f21451bcbf72adba8f2af1ff7703870053615c21"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6f7013d66a62eb46198b98e87e2074abcd50788b33bda7a409f08f431af8bd18"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6f7013d66a62eb46198b98e87e2074abcd50788b33bda7a409f08f431af8bd18"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6f7013d66a62eb46198b98e87e2074abcd50788b33bda7a409f08f431af8bd18"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "145bb430d16cda3c93f2f795adc3e9daf15c6fa658e8772841ce1c25a4ddbbeb"
    sha256 cellar: :any,                 x86_64_linux:      "adedc5fe794bbb88c29ff470fa8c23fef84498406c913f9399e270b12e5c2ad5"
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
