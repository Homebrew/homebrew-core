class Pscale < Formula
  desc "CLI for PlanetScale Database"
  homepage "https://www.planetscale.com/"
  url "https://github.com/planetscale/cli/archive/refs/tags/v0.362.0.tar.gz"
  sha256 "ba4754a44c82eeae5ef6cc027830cf4186feaa8b363d0f5d88d402be19d5b757"
  license "Apache-2.0"
  head "https://github.com/planetscale/cli.git", branch: "main"

  bottle do
    manifest_sha256 "da0e8dc6ae4fe2bf936275361da0f9d6b2e8f478d24190394c575ee3ad84974f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1d812416e1efb3b1db5b595c2076091a0c6240fe74d04c983b5606c2fb689504"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2264c9d4e77c8dc063682295cf9b5c0bfe3f8e62f95c697add14659b8746129b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5d1dae0dcb7f1fc69bc5177fccc22d8dbfa95da8d1376f3a743573bc93422c97"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "38e2e1c3032502d6adbd9e09955befbf95c25bd74ac5558cb24bbf393b1143ee"
    sha256 cellar: :any,                 x86_64_linux:      "08ef90a91dc2148c7ab75f92aba0aeab6a40375334e44b91439cebee1ce463b7"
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
