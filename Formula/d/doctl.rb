class Doctl < Formula
  desc "Command-line tool for DigitalOcean"
  homepage "https://docs.digitalocean.com/reference/doctl/"
  url "https://github.com/digitalocean/doctl/archive/refs/tags/v2.19.0.tar.gz"
  sha256 "4e8e21a7705d2f193dd6235d83fa2bc449057e04769f6076546e1c174a75ceb3"
  license "Apache-2.0"
  head "https://github.com/digitalocean/doctl.git", branch: "main"

  bottle do
    manifest_sha256 "172174ec14967d12a1105bffcee230ef72778a564d20bd94e19f25954c59c5b8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7129eb6650d10e4c134d616125dfa3742207134f291829f1444ad208be6a0e08"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7129eb6650d10e4c134d616125dfa3742207134f291829f1444ad208be6a0e08"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7129eb6650d10e4c134d616125dfa3742207134f291829f1444ad208be6a0e08"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "910d58ab2b5fdb6ab75705d362ddf6e55a41438293077b27751023bd5274f85c"
    sha256 cellar: :any,                 x86_64_linux:      "2d5ec45843cf5cfb0bfd6a886a6601afcb1fcdcac81f22a79becd445c9ec1340"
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
