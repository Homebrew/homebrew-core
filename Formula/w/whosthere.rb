class Whosthere < Formula
  desc "LAN discovery tool with a modern TUI written in Go"
  homepage "https://github.com/ramonvermeulen/whosthere"
  url "https://github.com/ramonvermeulen/whosthere/archive/refs/tags/v0.9.0.tar.gz"
  sha256 "6d7cc7691999a461535492ceee18bb7cfc1ad04d563123fb838de41712e85fb6"
  license "Apache-2.0"
  head "https://github.com/ramonvermeulen/whosthere.git", branch: "main"

  livecheck do
    url :stable
  end

  bottle do
    rebuild 1
    manifest_sha256 "03a7037c8fa8faf8ea00e01a54a30290b2dfca558efe9078756d6f097519d25f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "121096b48614faf3b95cb9f05e970600a6b904d01115cf3c00ae227441a285ad"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "121096b48614faf3b95cb9f05e970600a6b904d01115cf3c00ae227441a285ad"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "121096b48614faf3b95cb9f05e970600a6b904d01115cf3c00ae227441a285ad"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c5b529bbf6c5c27d559e0dd81a2ef48428772f49b12c848bad4ad6c3d5373e63"
    sha256 cellar: :any,                 x86_64_linux:      "8430ecb85124aed3aa05b48949de6764a54913072958248fe380ffae821316ff"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.versionStr=#{version}
      -X main.dateStr=#{time.iso8601}
    ]

    ldflags << "-X main.commitStr=#{Utils.git_short_head}" if build.head?
    system "go", "build", *std_go_args(ldflags: ldflags)
    generate_completions_from_executable(bin/"whosthere", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/whosthere --version")
    output = shell_output("#{bin}/whosthere --interface non_existing 2>&1", 1)
    assert_match "network_interface does not exist", output
  end
end
