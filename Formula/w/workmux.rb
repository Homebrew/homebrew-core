class Workmux < Formula
  desc "Git worktrees + tmux windows for zero-friction parallel dev"
  homepage "https://workmux.raine.dev"
  url "https://github.com/raine/workmux/archive/refs/tags/v0.1.287.tar.gz"
  sha256 "d04d17cada18178c56ade616ef0db2fb037855e9b2ed0f02e45fbbab54b1d873"
  license "MIT"

  bottle do
    manifest_sha256 "da9a25ac86f5eec266d7a7981c28f3031794a1fd89da21d5f9b07bd94244638b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7cc939190b86688911cd464d558a46a99bc4e714b8275f0d21c4fb8b1628609f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ffe61f34277d4633cf7e4ecaf56bc0e3efc5ccddd18a027ba10cd95d45e03842"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5dacee428c4b641f1bc3486cfe3f02ea01c6c54162693faca4accf7c4686b4d7"
    sha256 cellar: :any,                 arm64_linux:       "8bb0f2f29b3c640367b38af1b5b1c4a057e7c4e240449a095e2d48faaf2058b7"
    sha256 cellar: :any,                 x86_64_linux:      "4f7f481d96b107d13335c43256b7bbac283e9e639c8139a45aae6fda76b187a6"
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
