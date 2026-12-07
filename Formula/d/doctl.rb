class Doctl < Formula
  desc "Command-line tool for DigitalOcean"
  homepage "https://docs.digitalocean.com/reference/doctl/"
  url "https://github.com/digitalocean/doctl/archive/refs/tags/v2.14.1.tar.gz"
  sha256 "27457f892e7c5472792be41cc6022c345f2ec1839dd9617abd7895aeb9809bb2"
  license "Apache-2.0"
  head "https://github.com/digitalocean/doctl.git", branch: "main"

  bottle do
    manifest_sha256 "6be1e192dbe59c55cc0904f4c6e3f191bdff9303debe169f3668cceb2a4e5708"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "38b65bc936b5e4a95a0d912d32385d6ad2e37d7ce95c81036c1728d92fdebc70"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "38b65bc936b5e4a95a0d912d32385d6ad2e37d7ce95c81036c1728d92fdebc70"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "38b65bc936b5e4a95a0d912d32385d6ad2e37d7ce95c81036c1728d92fdebc70"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9208e0b257bec11f10f75759888a666bd75a230aa40d2a0d86e81f69128c1264"
    sha256 cellar: :any,                 x86_64_linux:      "3a3bba2fb274879ac10a8c5374b20faacb6272af6a474c548fe053e27141835d"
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
