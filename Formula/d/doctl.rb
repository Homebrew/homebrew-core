class Doctl < Formula
  desc "Command-line tool for DigitalOcean"
  homepage "https://docs.digitalocean.com/reference/doctl/"
  url "https://github.com/digitalocean/doctl/archive/refs/tags/v2.14.0.tar.gz"
  sha256 "74542674624880e7984bcf9cb903454604c4f3c75e878a2148ffe5bec9f161d7"
  license "Apache-2.0"
  head "https://github.com/digitalocean/doctl.git", branch: "main"

  bottle do
    manifest_sha256 "320fb773ec2eed34b5d91b5b97ca5fcd31a491c196eda21010cd6c8f14fb35b5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "73c19ecde1cb832787e1077d82e2358f77597476011e0287405d89be5e547982"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "73c19ecde1cb832787e1077d82e2358f77597476011e0287405d89be5e547982"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "73c19ecde1cb832787e1077d82e2358f77597476011e0287405d89be5e547982"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "81fa3a4aa963abb2529849c199a4e98b92533d1e16fcd30c5f40187875494192"
    sha256 cellar: :any,                 x86_64_linux:      "fc71839c63b69ab9a406b928239eef5f3cd3e0d8cc91ac0d2ffbecc7578f0b79"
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
