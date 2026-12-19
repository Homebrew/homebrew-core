class Infisical < Formula
  desc "CLI for Infisical"
  homepage "https://infisical.com/docs/cli/overview"
  url "https://github.com/Infisical/cli/archive/refs/tags/v0.46.3.tar.gz"
  sha256 "238560b00d6dc387809c8f68e3fc2eea0f7621e85d3dedf236aca8dba5fe1f7c"
  license "MIT"
  head "https://github.com/Infisical/cli.git", branch: "main"

  bottle do
    manifest_sha256 "f8252f8b6953cf9ec73370b7712b94be173d4bbd4ede68aacad12690d5d8ea63"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e96a496170fa7c653fbcb73b30ad01167397fb2504a886f266fbc6dc7aff5211"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e96a496170fa7c653fbcb73b30ad01167397fb2504a886f266fbc6dc7aff5211"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e96a496170fa7c653fbcb73b30ad01167397fb2504a886f266fbc6dc7aff5211"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b871b93095261ca4a7c6d24be1c0f54275feba1d41c008873698aff246142da1"
    sha256 cellar: :any,                 x86_64_linux:      "c20386458c2feeb38139c94403a27a78e5602f9244ffd45b1feb6e388c435e11"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/Infisical/infisical-merge/packages/util.CLI_VERSION=#{version}]
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"infisical", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/infisical --version")

    output = shell_output("#{bin}/infisical reset")
    assert_match "Reset successful", output

    output = shell_output("#{bin}/infisical agent 2>&1")
    assert_match "starting Infisical agent", output
  end
end
