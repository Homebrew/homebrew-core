class Doctl < Formula
  desc "Command-line tool for DigitalOcean"
  homepage "https://docs.digitalocean.com/reference/doctl/"
  url "https://github.com/digitalocean/doctl/archive/refs/tags/v2.12.2.tar.gz"
  sha256 "1f9aaeb1ce664caace0f644636362215d0b4975f7eb6c4611ee61847a9ea7613"
  license "Apache-2.0"
  head "https://github.com/digitalocean/doctl.git", branch: "main"

  bottle do
    manifest_sha256 "27249eea442a2f1fcb5de43c36ba700bcca75a9fc656d75546831c86d945269e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ac7473d9c22f069594edc55b1fb267aa6b5ca10fe1bb40b136507ccd7bbd8064"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ac7473d9c22f069594edc55b1fb267aa6b5ca10fe1bb40b136507ccd7bbd8064"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ac7473d9c22f069594edc55b1fb267aa6b5ca10fe1bb40b136507ccd7bbd8064"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "65d3693cfb93b56ef710dbf0db03b2b1630b12149b5fa7b7b90d9648b0429808"
    sha256 cellar: :any,                 x86_64_linux:      "27e8afbc225eb1b80e38438e525ffac5d70d997f91371563c366348d59601d84"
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
