class KosliCli < Formula
  desc "CLI for managing Kosli"
  homepage "https://docs.kosli.com"
  url "https://github.com/kosli-dev/cli/archive/refs/tags/v2.65.3.tar.gz"
  sha256 "d6d2d806876f15c0f7440dd62ed5898d43d6c147c7d6aa9e48c6bd97f716841e"
  license "MIT"
  head "https://github.com/kosli-dev/cli.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "a7b6a2c4aec80c3b999fa5ca5d2ecb07c5fd57e9c74b0cffb95076cbf1bf5a10"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "29baa105cc5d0d97b86c21e39493db926682c646b8fe8224bfa2be5d226ab569"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "94eaa7c4d12efa67804060a48dd17f4857e7aaf4b0bc39e9cb101de318e44dcd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2d546c87dd516a8fb7a3c1b32298b079f754457e922102033b1b9460fbfc3820"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1d5073de4904f4e16f008c6720aee80a6167c0e3e1e4f2d56112a62e07a1ad9d"
    sha256 cellar: :any,                 x86_64_linux:      "6700f314c63a7e74e9dce41fbc1d92274e1ebfa27bc36a45ba22a272fcd128fa"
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
