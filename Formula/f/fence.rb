class Fence < Formula
  desc "Lightweight sandbox for commands with network and filesystem restrictions"
  homepage "https://github.com/fencesandbox/fence"
  url "https://github.com/fencesandbox/fence/archive/refs/tags/v0.1.70.tar.gz"
  sha256 "197bc9c0ba83809a2bb1d0f69e0a94ed70b6ab9a209794b8e2a977e5a5480a38"
  license "Apache-2.0"
  head "https://github.com/fencesandbox/fence.git", branch: "main"

  bottle do
    manifest_sha256 "8494aa8e4bf6a233c58be39d95531cad53f6c2b99aa5881cbd8c0cf7913dfd15"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "50eeb86c83581363f3714e9a0e87215ed62918275fada4dd0504aa60f44da70d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "50eeb86c83581363f3714e9a0e87215ed62918275fada4dd0504aa60f44da70d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "50eeb86c83581363f3714e9a0e87215ed62918275fada4dd0504aa60f44da70d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "401e272cc99889ee5c4fb1bc875ec66ad0eed51db38a15993d483c38c18c15a9"
    sha256 cellar: :any,                 x86_64_linux:      "8532cc7d02fd82570c2c312c5af69a61a96ac632c6d116d1a561380e3faaacf1"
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
