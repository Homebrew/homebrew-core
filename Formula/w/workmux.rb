class Workmux < Formula
  desc "Git worktrees + tmux windows for zero-friction parallel dev"
  homepage "https://workmux.raine.dev"
  url "https://github.com/raine/workmux/archive/refs/tags/v0.1.286.tar.gz"
  sha256 "96537132556f67143da6d4ed33d6120011061326510a224c2b7ff9358ead07d5"
  license "MIT"

  bottle do
    manifest_sha256 "c0e6f691faf4bdd34dae85e8b526def98e3d0a6d984cf8702ee33d978d44f831"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0e668b815ba6dd7beb58db4b803d9d2ea921449ef166279835459eaf2c9614f5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "646f12745d0d26d863f5a5d89fe40cc90dd486dc7959edfc83e0303870545a0f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "58bdd224eaf4263aa044f138996864747794712f759ea1e63f5efe8ed219b8ff"
    sha256 cellar: :any,                 arm64_linux:       "00fa00be183d8780180f0833128bb5ddc45f95ad95777001103ad771b0895125"
    sha256 cellar: :any,                 x86_64_linux:      "07ef0fef852eaa980d224a170022142782a8245410463bea1b509ebda1608d89"
  end

  depends_on "rust" => :build
  depends_on "tmux"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"workmux", "completions")
  end

  test do
    socket = testpath/"tmux.sock"
    mkdir testpath/"repo" do
      system "git", "init"
      system "git", "-c", "user.name=brew", "-c", "user.email=brew@test", "commit", "--allow-empty", "-m", "init"
      system "tmux", "-S", socket, "new-session", "-d"
      server_pid = shell_output("tmux -S #{socket} display -p '\#{pid}'").chomp
      ENV["TMUX"] = "#{socket},#{server_pid},0"

      assert_match "Successfully created worktree and tmux window", shell_output("#{bin}/workmux add brew-test")
      assert_equal (testpath/"repo__worktrees/brew-test").to_s, shell_output("#{bin}/workmux path brew-test").chomp
    ensure
      system "tmux", "-S", socket, "kill-server"
    end
  end
end
