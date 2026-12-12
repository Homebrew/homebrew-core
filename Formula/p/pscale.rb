class Pscale < Formula
  desc "CLI for PlanetScale Database"
  homepage "https://www.planetscale.com/"
  url "https://github.com/planetscale/cli/archive/refs/tags/v0.363.0.tar.gz"
  sha256 "3ef1e8b247cdf1a6468017ad62b54bb1d67142af0a3e4e6124ac8246136fa35e"
  license "Apache-2.0"
  head "https://github.com/planetscale/cli.git", branch: "main"

  bottle do
    manifest_sha256 "0d0b1d61e69b823e907b0252083eb7c7f5a7e9a7db3cc2507eb2b3362bfc55b9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "012bdd143ec3c495316cd2f74b731f5acb984ae714ab284be1b98b001a216e0b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "12a9a048a650dd3911c9afc92373e104e83ff86af2aaaca772d8a0a5b468df82"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4bb20e61a6eda0703446f01d329ae56c301b1d969d9e37249b5688b209b1164d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e3c0063ecdc5d6fa107dc4658760c12a74fa7f36d806ab0e1b3e5232cda97f8e"
    sha256 cellar: :any,                 x86_64_linux:      "d2d0b4933fa02b208cd41b5ee87d16da24fbc29e4dfbe0729376414e64e54add"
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
