class KosliCli < Formula
  desc "CLI for managing Kosli"
  homepage "https://docs.kosli.com"
  url "https://github.com/kosli-dev/cli/archive/refs/tags/v2.65.0.tar.gz"
  sha256 "7998a8bdd6b02c71396592453c26362502e86170e237ebed4706c7685c5c70e0"
  license "MIT"
  head "https://github.com/kosli-dev/cli.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "a36554e11b2f288341d07b69c39a0c8082e2b7aa8f0c769b16f50191e9c49ec6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "52516de0cf8eed1d2719fec0f90e8b0607b68751d7a65365c96f43733cf94436"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ac1c9b60e6284c188eb23fb63454b9a88a1aee745f438a49a7b940dde440dc56"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5828de9f2e18eba5b1aada9717eb9c031f63154af10d55486d5dd701e9730333"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "97c857d61a7e55d07005ded08e22e29db3e536466c211dbf684252437f654a46"
    sha256 cellar: :any,                 x86_64_linux:      "da23280d4cb0652e63145cfc42853efb1740f5f41eb78b37b4c05741bed9d108"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/kosli-dev/cli/internal/version.version=#{version}
      -X github.com/kosli-dev/cli/internal/version.gitCommit=#{tap.user}
      -X github.com/kosli-dev/cli/internal/version.gitTreeState=clean
    ]
    system "go", "build", *std_go_args(output: bin/"kosli", ldflags:), "./cmd/kosli"

    generate_completions_from_executable(bin/"kosli", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kosli version")

    assert_match "OK", shell_output("#{bin}/kosli status")
  end
end
