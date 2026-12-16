class Pscale < Formula
  desc "CLI for PlanetScale Database"
  homepage "https://www.planetscale.com/"
  url "https://github.com/planetscale/cli/archive/refs/tags/v0.366.0.tar.gz"
  sha256 "ff095055db5a22ffb4733dc314b3fc0196fa6468599e293a143e837ce1be674d"
  license "Apache-2.0"
  head "https://github.com/planetscale/cli.git", branch: "main"

  bottle do
    manifest_sha256 "7e75569281264341a54e3401c778171cfb98f3bbc83147e79a96e417db4f9532"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c4cd770c048c7f1e057e745cc35b0d3c7ce3237ecc6d99ebf7b96be2879197f7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "40132f778eb61aa11500b1c82d1d007a078faebae2c87492ff4fd0293d83a528"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e3acb811f1262a74deaa7ac7fce41f882bcc9a0ed65ca460230da6a316455a2a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a44d1554a06b31901e7e6b7f4a6b847787109a236ebbfefb84a7eb70a8f0f531"
    sha256 cellar: :any,                 x86_64_linux:      "7ce76788b271bc35f43eed42062b78f13c511e067d2dd1797a659cfc2c4924cf"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser), "./cmd/pscale"

    generate_completions_from_executable(bin/"pscale", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pscale version")

    assert_match "Error: not authenticated yet", shell_output("#{bin}/pscale org list 2>&1", 2)
  end
end
