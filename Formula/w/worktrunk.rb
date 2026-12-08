class Worktrunk < Formula
  desc "CLI for Git worktree management, designed for parallel AI agent workflows"
  homepage "https://worktrunk.dev"
  url "https://github.com/max-sixty/worktrunk/archive/refs/tags/v0.84.0.tar.gz"
  sha256 "3fa4051e393b5c23d7f518db51435251ff7d9c9627aab1a499f322d582a143d4"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/max-sixty/worktrunk.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "c857c68177c29d58fc628539110de745dadfee91dddb7c31d7daf3580355f294"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a851a48ef528b1fd5dc2815d31bbbf8ad7e17ed72d65288b2756a8bd67280109"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1cab811b417ffcfa775df45fd5bd0bd03cdc5bd1a497506cc4add8ebe4afdf69"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fb82d5da7334d408a179122786b2f7d8549ed93a1a3959f0b86f658b94b9f6dd"
    sha256 cellar: :any,                 arm64_linux:       "54f183d13c75f216db1a913ae2284b4a86c2ea4fea0fe93b16fd75770c364342"
    sha256 cellar: :any,                 x86_64_linux:      "1b4a36bcf351b31cf1e807b28c9fe19b0449b43d1a4f2a4b19575660660275c9"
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
