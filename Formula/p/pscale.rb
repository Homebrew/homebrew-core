class Pscale < Formula
  desc "CLI for PlanetScale Database"
  homepage "https://www.planetscale.com/"
  url "https://github.com/planetscale/cli/archive/refs/tags/v0.364.0.tar.gz"
  sha256 "3b5e7c6a7fc3487a6ad8b3d4022db1b0f8f73717610eab80a2a516742f235846"
  license "Apache-2.0"
  head "https://github.com/planetscale/cli.git", branch: "main"

  bottle do
    manifest_sha256 "70bec3afdc1dadffe4f95c5f1783efe460e466fca7b1a75f7eaf5333311d6e29"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "283bccda5f042de3419c3ff2e1d27f9992d9e1c663a6d23c544c49748effc61b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6efbd13ff7a56be7ccc30a1fb5e9e14f39a0624cd1fa9fa8e9c984fe31218024"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a98febc18c6f04112b4b194d3fd85f896535cd14ed5e5833b2c802aa7d7d1156"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7af25db8a9c97212bf6a5d53d5d3c28da0b486fc109faa83dcec0020f31587f8"
    sha256 cellar: :any,                 x86_64_linux:      "6fe589831b9b4f8efa6681903d05dc4ef02bf6f67add880444a51b9b87c869bf"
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
