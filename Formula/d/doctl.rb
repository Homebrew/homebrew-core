class Doctl < Formula
  desc "Command-line tool for DigitalOcean"
  homepage "https://docs.digitalocean.com/reference/doctl/"
  url "https://github.com/digitalocean/doctl/archive/refs/tags/v2.16.0.tar.gz"
  sha256 "d2a0f036c2ad2e5b10dec06d1386aac99421443723cf0bdd516676747b1ad92f"
  license "Apache-2.0"
  head "https://github.com/digitalocean/doctl.git", branch: "main"

  bottle do
    manifest_sha256 "42b0a7d807d69f6c6a8ceb1bff62292bc7518f6b6bad46399ffc8118ed5a648d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bfa1e3656e36957c033da956813ac28bde61283de6aa84ba54844884b0da29db"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bfa1e3656e36957c033da956813ac28bde61283de6aa84ba54844884b0da29db"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bfa1e3656e36957c033da956813ac28bde61283de6aa84ba54844884b0da29db"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4cc5756692d696dfe5cc4bc03213685d21598751c3873de19f9fad6c1f86fbdc"
    sha256 cellar: :any,                 x86_64_linux:      "4ed013f85cc428aa8e1ddeffd7c1064db3fa852982c2e31f0f63eca7fe081d08"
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
