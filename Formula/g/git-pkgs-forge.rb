class GitPkgsForge < Formula
  desc "Go library and CLI for working with git forges"
  homepage "https://github.com/git-pkgs/forge"
  url "https://github.com/git-pkgs/forge/archive/refs/tags/v0.12.0.tar.gz"
  sha256 "f2e11aa71109423b132be2b3a3bc51a63b3364db6e62640a365c27e5785b9136"
  license "MIT"
  head "https://github.com/git-pkgs/forge.git", branch: "main"

  bottle do
    manifest_sha256 "831f4eb9273e51c7477bb3c643affe4b5610cb3c433827a0ed417747b1a46870"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f3b50e84f9a5812c12dafe298fed29e9540e7d27d77a5cbe8009c725bc0da304"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f3b50e84f9a5812c12dafe298fed29e9540e7d27d77a5cbe8009c725bc0da304"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f3b50e84f9a5812c12dafe298fed29e9540e7d27d77a5cbe8009c725bc0da304"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9af2c42670f495c40688ceca7542e103e7143cd89b769a7566fa34897ec11657"
    sha256 cellar: :any,                 x86_64_linux:      "ec816090ddc2e53f10cad815662a77325fdc191282f53e37cf1f8878c9ac1b9a"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/git-pkgs/forge/internal/cli.Version=#{version}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"forge"), "./cmd/forge"
    generate_completions_from_executable(bin/"forge", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/forge version")

    output = shell_output("#{bin}/forge repo view 2>&1", 128)
    assert_match "Error: reading remote \"origin\"", output
  end
end
