class Worktrunk < Formula
  desc "CLI for Git worktree management, designed for parallel AI agent workflows"
  homepage "https://worktrunk.dev"
  url "https://github.com/max-sixty/worktrunk/archive/refs/tags/v0.86.0.tar.gz"
  sha256 "2e7c99d9ac58771404f7e9d576be6df72062850787f301bd05fc64197441202b"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/max-sixty/worktrunk.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "a2b5e30fc97e75e3dd775a94acef7e00583806a686073953407a749580a5f7d4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7d49037391f27b0cf1bfa1f587c950c3d500c7d993299b0da15340a337096bfd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9c4403abb6ed04d17c7c5b5bf964067c5d3e56959bb1fd716f8a50e8dbe410fa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "82190091f35cfa0ebd5bedf5ec37db11d17d59a9329ac82a0e95f07bc71b5af8"
    sha256 cellar: :any,                 arm64_linux:       "f74077368ce3ecc5a990404242f97abdb63c08a4d2c058d61f61cf418abb4eca"
    sha256 cellar: :any,                 x86_64_linux:      "def67648e13b096582fb249e62e43dff98588feb1a3029c52d762f67e6b6f691"
  end

  depends_on "rust" => :build
  depends_on "git" => :test # Needs git 2.43+

  conflicts_with "wiredtiger", because: "both install `wt` binaries"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["VERGEN_GIT_DESCRIBE"] = "v#{version}"

    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"wt", "config", "shell", "completions")
  end

  test do
    system "git", "init", "test-repo"

    cd "test-repo" do
      system "git", "config", "user.email", "test@example.com"
      system "git", "config", "user.name", "Test User"
      system "git", "commit", "--allow-empty", "-m", "Initial commit"

      # Test that wt can list worktrees (output includes worktree count)
      output = shell_output("#{bin}/wt list 2>&1")
      assert_match "Showing 1 worktree", output
    end
  end
end
