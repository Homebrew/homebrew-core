class Worktrunk < Formula
  desc "CLI for Git worktree management, designed for parallel AI agent workflows"
  homepage "https://worktrunk.dev"
  url "https://github.com/max-sixty/worktrunk/archive/refs/tags/v0.85.1.tar.gz"
  sha256 "d3a855a669218e4d838df7ebf9435067248b26a980a7d713e5a1112a4d20a813"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/max-sixty/worktrunk.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "f185964385dd0f0cfe0e377faa9d2ad5b846868151754f0cff0eeec5ba90d83b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "76ca1d54ddcde9caaa9545ea26f20e4134b2a7d59027f6f1c1d335df39a2c625"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0d6da04fd07b54f30a529701d21b0897f4cb4ee80b3ca212ad7edcdaefec8ad6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "524cf6ee5282da7413e96b3fab6ea5dcc8a0df4661c76abca5205aa84b20bd1e"
    sha256 cellar: :any,                 arm64_linux:       "f35e459f05ee46f5ff00d832b84c19a28cf64fc3bdfd1a9e5771b38aede4e727"
    sha256 cellar: :any,                 x86_64_linux:      "c599d46a83c7cc267168278247ee724d04840966620129c437339439ba237f3e"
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
