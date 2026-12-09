class Fence < Formula
  desc "Lightweight sandbox for commands with network and filesystem restrictions"
  homepage "https://github.com/fencesandbox/fence"
  url "https://github.com/fencesandbox/fence/archive/refs/tags/v0.1.68.tar.gz"
  sha256 "e8a6dc03cf8e01f1ec18baa237c39c23971c51776e1c352cc16b2481f23b42b8"
  license "Apache-2.0"
  head "https://github.com/fencesandbox/fence.git", branch: "main"

  bottle do
    manifest_sha256 "b95c174fcd313b21314484cb1ec78f4b570a695f2070a8dbfbcaeb99d2764c92"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b5488336bb96c7d424f3f81cc52e2305a58aa4efb86bcb57ba0d91e9c14499df"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b5488336bb96c7d424f3f81cc52e2305a58aa4efb86bcb57ba0d91e9c14499df"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b5488336bb96c7d424f3f81cc52e2305a58aa4efb86bcb57ba0d91e9c14499df"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "dfc01f6378b95c6df8ce74c4153c688f1589549496677e69c707dde38bbcd68c"
    sha256 cellar: :any,                 x86_64_linux:      "7e546e35dff5c5685c8e29db27f184c5e9026a421d527a33add1ebd5118a108d"
  end

  depends_on "go" => :build

  on_linux do
    depends_on "bubblewrap" => :no_linkage
    depends_on "socat" => :no_linkage
  end

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.version=#{version}
      -X main.buildTime=#{time.iso8601}
      -X main.gitCommit=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/fence"

    generate_completions_from_executable(bin/"fence", "completion", shells: [:bash, :zsh, :fish, :pwsh])
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/fence --version")

    # General functionality cannot be tested in CI due to sandboxing,
    # but we can test that config import works.
    (testpath/".claude/settings.json").write <<~JSON
      {}
    JSON
    system bin/"fence", "import", "--claude", "-o", testpath/".fence.json"
    assert_path_exists testpath/".fence.json"
  end
end
