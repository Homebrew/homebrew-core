class Pscale < Formula
  desc "CLI for PlanetScale Database"
  homepage "https://www.planetscale.com/"
  url "https://github.com/planetscale/cli/archive/refs/tags/v0.367.0.tar.gz"
  sha256 "7d5ee0fdd77a0157219f8b490cd57cf1617bf2e073cf010c5a1249c0001f51e3"
  license "Apache-2.0"
  head "https://github.com/planetscale/cli.git", branch: "main"

  bottle do
    manifest_sha256 "f354e43437e38b6700b6842ff4ff1d5dc77f87db09e83c89e76d821c39891337"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3cdcff4f8edd453a4708b77520b2ca41ba6186aae5be505abe30c048fe1257ec"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8b07db0155163b5b2b7283ddf8ae92e90f1f7f17a4a386d45a5be2e11c73e378"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "12a1f772741997c5ebd8084c889f2e1c6c0c1122685af83e5675ea0319a1a124"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "738529034f22863037759e8bf64b3065269d919f471702f080f1eb64e340b47d"
    sha256 cellar: :any,                 x86_64_linux:      "c9ca116631817009d63cf38383009fe39eb696dceb15db627e27305ef4df5812"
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
