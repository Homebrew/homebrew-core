class Workmux < Formula
  desc "Git worktrees + tmux windows for zero-friction parallel dev"
  homepage "https://workmux.raine.dev"
  url "https://github.com/raine/workmux/archive/refs/tags/v0.1.289.tar.gz"
  sha256 "bcc9c4834fd89e4c0560b049adfc866932cb7e5d389a0237b257046535bb3720"
  license "MIT"

  bottle do
    manifest_sha256 "753cb75948310e4338b6c8c3905fcbbf516dd86c19a81524decc7a65b813ec2a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d6df21afbb2ddd2aea94986e47a9abc8d7002102889bc34b9075563188da2e56"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "07c2d1574ecf5287f276492e6881df2a5b453202cd5cf9f8e83b20fa86dabc68"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9a559732c77477b2f765bd677ebf67e678de2ae15c32f2479d3e005d76cc832e"
    sha256 cellar: :any,                 arm64_linux:       "46c2f08b51df07d527451d29d52cf4809b53f3c88121d03e5a9e98bcaaae793f"
    sha256 cellar: :any,                 x86_64_linux:      "a8071b0e6bef7ed690ab25699985cae1207fc3692f1f6a39b228f48ec5ed01c3"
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
