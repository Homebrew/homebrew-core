class Istioctl < Formula
  desc "Istio configuration command-line utility"
  homepage "https://istio.io/"
  url "https://github.com/istio/istio/archive/refs/tags/1.32.2.tar.gz"
  sha256 "a4eb7663ef4a33b42821bdba54e71a201d7944259bc68c2235e04e89e9f594be"
  license "Apache-2.0"
  head "https://github.com/istio/istio.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "3648d2c62970e5099850a7cb1e7937d55e3e20ffe71d7b7a3e6610ce63a31d2c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0ec4d83b69525b71282222bc44b53f9a209b8dac140402b04c8310b9cd0bc2a8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5ecd1569be6fa5bcf2760c25416dcb1a7b4e669ba39c5b9b3279e3182cab7c68"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "81e8bc0c33b0defaa78d7b9cceff37b5589426de85c164a6108cae8af5eed742"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2020a1758e23b7fac3dd0a0ab448cb4079bbab15b09eb4aead1aa1543057b5f1"
    sha256 cellar: :any,                 x86_64_linux:      "a78f0b662891b671a7f9c25be5305f5f84af123ad5c5ed1129ddc5d63afcda1d"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X istio.io/istio/pkg/version.buildVersion=#{version}
      -X istio.io/istio/pkg/version.buildGitRevision=#{tap.user}
      -X istio.io/istio/pkg/version.buildStatus=#{tap.user}
      -X istio.io/istio/pkg/version.buildTag=#{version}
      -X istio.io/istio/pkg/version.buildHub=docker.io/istio
    ]
    system "go", "build", *std_go_args(ldflags:), "./istioctl/cmd/istioctl"

    generate_completions_from_executable(bin/"istioctl", shell_parameter_format: :cobra)
    system bin/"istioctl", "collateral", "--man"
    man1.install Dir["*.1"]
  end

  test do
    assert_equal "client version: #{version}", shell_output("#{bin}/istioctl version --remote=false").strip
  end
end
