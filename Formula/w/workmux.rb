class Workmux < Formula
  desc "Git worktrees + tmux windows for zero-friction parallel dev"
  homepage "https://workmux.raine.dev"
  url "https://github.com/raine/workmux/archive/refs/tags/v0.1.290.tar.gz"
  sha256 "8b30338553188655b74abd7bfd009a79472d65f945ef0c4ea3d97ff530d85c81"
  license "MIT"

  bottle do
    manifest_sha256 "41d779bfb3dafa9898d021f9b426c8d0c6157bac4218a4fe4c0f29d238e3a869"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f9ac6d09a01fbef530513db11bebf1019180dd5ebd93b725a5ada4ee322f1f73"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cdc3e038985b1005c1a5ba94ca38b246ed66ed7ad895b19afecba61bbb92afd6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "770d3012b139ec54fd88ac4a40f4e764495921517e262c2fb357e0a48bae8365"
    sha256 cellar: :any,                 arm64_linux:       "b939a8b0b031f4d613bc533e5fad4f00f4b819212dad080d12f998cfdab98d7a"
    sha256 cellar: :any,                 x86_64_linux:      "1839848f0d88178de76b74a37b6bc28b2419f383bd5a74766428c00aeb894858"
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
