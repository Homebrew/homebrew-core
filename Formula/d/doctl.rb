class Doctl < Formula
  desc "Command-line tool for DigitalOcean"
  homepage "https://docs.digitalocean.com/reference/doctl/"
  url "https://github.com/digitalocean/doctl/archive/refs/tags/v2.13.0.tar.gz"
  sha256 "f6a1081658cd883cfdc38bd2a82b6319b44ac67cbbd672ad3647ed9eccd1b77a"
  license "Apache-2.0"
  head "https://github.com/digitalocean/doctl.git", branch: "main"

  bottle do
    manifest_sha256 "a2a3a2901dcf9cceaa3d7e66f8c994efd5409f0126ed7d20d0bc0e5677e18a70"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "aa2ca622407ea5ca8e2ec7b18a9805ca087563b470017e6e684d10f048d955ae"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "aa2ca622407ea5ca8e2ec7b18a9805ca087563b470017e6e684d10f048d955ae"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "aa2ca622407ea5ca8e2ec7b18a9805ca087563b470017e6e684d10f048d955ae"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "363507bb8de816ae6f2d46dc467662530d4ff29cd5b1def5df4422b832d3ea6d"
    sha256 cellar: :any,                 x86_64_linux:      "5d761a6f74f3a72864bf1ef59c36b345ddde62490ef05e30b6c3e32334e63d17"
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
