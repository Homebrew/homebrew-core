class Pscale < Formula
  desc "CLI for PlanetScale Database"
  homepage "https://www.planetscale.com/"
  url "https://github.com/planetscale/cli/archive/refs/tags/v0.360.0.tar.gz"
  sha256 "aa2cd22d33047e980e6610b7e264e7c620706822aad7839443c18ba774a06302"
  license "Apache-2.0"
  head "https://github.com/planetscale/cli.git", branch: "main"

  bottle do
    manifest_sha256 "ebe9dd27992150a589c8cb152b550f361bbe0907e2b0f2487eca7d0850fcd5f1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5af0d95d1641050c7c98d9b396947165334fb2622b6dd17fc623ca9c84c7de50"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5255052b48d15c1d1fdef883e6c529cceecd741f7bfe4f5162f1b1a3e33598ad"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f9e7744f6c13e5133a572ff464f1657065cb48d144c18ff1e5ecb662e47132c1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d776677ad99cfd62814eba23dbb7b2f575b348965f658adf53bd3f03d6a61399"
    sha256 cellar: :any,                 x86_64_linux:      "f0531edd81c9c29c62b32a4edf9cd73a35e79e9a746508669fc8ca780b820893"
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
