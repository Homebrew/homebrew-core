class Redress < Formula
  desc "Tool for analyzing stripped Go binaries compiled with the Go compiler"
  homepage "https://github.com/goretk/redress"
  url "https://github.com/goretk/redress/archive/refs/tags/v1.2.109.tar.gz"
  sha256 "1a9b06aa6421687c449e381c48176197a636493e41c63a60887d8f2ec1dcd124"
  license "AGPL-3.0-only"
  head "https://github.com/goretk/redress.git", branch: "develop"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "bafc01235c6f10b4b5967f362f84dfa0ed41b9194af8222921abcfe0240975d3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b87409f5b7f820fe73b156b1f2d0630ffa32952f2dff85c7101e3e753a16d5b7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e686e2c2e2293a702fe9f704c7943992fef3c59fea200745ef683a194e022806"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b35bf7491b7e312dd09b41215a444e6672d157018035e2637880cdc0a2eafe80"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "354f42b23637d65f2e7b5e4a86df442f97eadfa5555cc989d012530a58aa239a"
    sha256 cellar: :any,                 x86_64_linux:      "a1b245eb7f4820499c73a64390c6ca882b03e4fa022333121d6a112c6e037856"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # https://github.com/goretk/redress/blob/develop/Makefile#L11-L14
    gore_version = File.read(buildpath/"go.mod").scan(%r{goretk/gore v(\S+)}).flatten.first

    ldflags = %W[
      -X main.redressVersion=#{version}
      -X main.goreVersion=#{gore_version}
      -X main.compilerVersion=#{Formula["go"].version}
    ]

    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"redress", shell_parameter_format: :cobra)
  end

  test do
    assert_match "Version:  #{version}", shell_output("#{bin}/redress version")

    test_bin_path = bin/"redress"
    output = shell_output("#{bin}/redress info '#{test_bin_path}'")
    assert_match "Build ID", output
  end
end
