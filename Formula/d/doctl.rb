class Doctl < Formula
  desc "Command-line tool for DigitalOcean"
  homepage "https://docs.digitalocean.com/reference/doctl/"
  url "https://github.com/digitalocean/doctl/archive/refs/tags/v2.20.0.tar.gz"
  sha256 "bb65d9136d4d01f44ed9356e495c378a2632cccd6e07687d54e01b40040e1a98"
  license "Apache-2.0"
  head "https://github.com/digitalocean/doctl.git", branch: "main"

  bottle do
    manifest_sha256 "afafe6b54388c3d18dd531786ed181ad93b71e22361511b23c6a44f11718c3ab"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "41fd0cbc3e4dc511f894dbf274bc85d49030ddbae39e2434ace6b0e0146ef844"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "41fd0cbc3e4dc511f894dbf274bc85d49030ddbae39e2434ace6b0e0146ef844"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "41fd0cbc3e4dc511f894dbf274bc85d49030ddbae39e2434ace6b0e0146ef844"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "43184bd116ae96ecc051f7db44fea69819773695fc461d08c4d43040e3f48a0e"
    sha256 cellar: :any,                 x86_64_linux:      "289ad085714f65225bef12da4c9a598d329fa0cf6a82c8256d75c5d9d6279e71"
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
