class DejaVu < Formula
  desc "Local searchable memory over the session histories of coding agents"
  homepage "https://github.com/vshulcz/deja-vu"
  url "https://github.com/vshulcz/deja-vu/archive/refs/tags/v0.26.1.tar.gz"
  sha256 "c483bfc5c06ba0978368f704ee2f2797e5cb4e67a7a20e652831a43ac15a277c"
  license "MIT"
  head "https://github.com/vshulcz/deja-vu.git", branch: "main"

  bottle do
    manifest_sha256 "ab695463efcdae67214c5884cb47330b0bee6648d28ea1117d7f544f4b1009df"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2ec6761bf66fa992f1547594ee62d1beaaa800e2624eee92fcce3567f534056a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2ec6761bf66fa992f1547594ee62d1beaaa800e2624eee92fcce3567f534056a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2ec6761bf66fa992f1547594ee62d1beaaa800e2624eee92fcce3567f534056a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "46365f88b18f2033f56be288de31f5096210b755e3994c86547366cdfde82e8d"
    sha256 cellar: :any,                 x86_64_linux:      "619c6c6ab983cebc47b3b20d43d539b9db3d7765e821759c3686a5026770857a"
  end

  depends_on "go" => :build

  conflicts_with "deja", because: "both install `deja` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version}"
    system "go", "build", *std_go_args(ldflags:, output: bin/"deja"), "./cmd/deja"

    generate_completions_from_executable(bin/"deja", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/deja version")
    assert_match '"schema_version": 2', shell_output("#{bin}/deja doctor --json --offline")
    assert_match "no matches", shell_output("#{bin}/deja search nothing-is-indexed-here 2>&1")
  end
end
