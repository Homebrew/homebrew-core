class KosliCli < Formula
  desc "CLI for managing Kosli"
  homepage "https://docs.kosli.com"
  url "https://github.com/kosli-dev/cli/archive/refs/tags/v2.61.0.tar.gz"
  sha256 "63ffda261964b74a5ecf5a59e09fa3c2840d7f7e90a75484224b640182bfa68b"
  license "MIT"
  head "https://github.com/kosli-dev/cli.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "1d4e1b14fb8de7f5d7232c4bfcbfda9f58a64bc603e66ee26c4651848901e6bb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "751e6e8b76b9057a78925a0119e3bdb2430898060ed924f5fb6f9025023b7aff"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cf2fcfdd6ed2f2ad99d54013cdd0e1b4cbbd7e6ad437cb92d0c63a9f62cb3408"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c813c831bd63beabeaa3c7e45780c45f34ebe637c7ea311de9d1938b63c675ec"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1df5923eb5b8e8e78cbb0b3a06e67ee5637af0e5f3b58670c66eb11c0076ea27"
    sha256 cellar: :any,                 x86_64_linux:      "4f85dcf8fa331c820e347a069017c160e6d7ffe3e80a1ab6530761d516675392"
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
