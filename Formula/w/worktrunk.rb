class Worktrunk < Formula
  desc "CLI for Git worktree management, designed for parallel AI agent workflows"
  homepage "https://worktrunk.dev"
  url "https://github.com/max-sixty/worktrunk/archive/refs/tags/v0.85.0.tar.gz"
  sha256 "fd775156bd8b44ba09b810b3525c5917540316d7ecfba9564f0dbd6f345c07d2"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/max-sixty/worktrunk.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "fe82a869544c65d956bb52da9b61fe7a35b735e619ba9544d19a5ff651c2f6c0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3bb8f0706723fc007449a3514cc07eae918d05eb94df60f7357287254b60e0c0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "865533c4a33c3857ef7c8e224f1b9ba700c3335d0f81b482716023d887e55715"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5dbd137dbdfe2f187020cc53a1849c63a9fa4ec7f2b9dd0ad3ad071b76b3a01c"
    sha256 cellar: :any,                 arm64_linux:       "5330b7099d9558422a19f9770b4f2cb311af765bd6a7e4cbb8379fd4d8b3b16d"
    sha256 cellar: :any,                 x86_64_linux:      "04703b06a8917cf60e18b0612244d00ac73e67fe9b40a13d714368e1bdcb66ba"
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
