class Workmux < Formula
  desc "Git worktrees + tmux windows for zero-friction parallel dev"
  homepage "https://workmux.raine.dev"
  url "https://github.com/raine/workmux/archive/refs/tags/v0.1.285.tar.gz"
  sha256 "661a404c6484bc451f364e7f853f714fab44fc564fb4a2d65f2d6c24ddd3e08e"
  license "MIT"

  bottle do
    manifest_sha256 "cb337248b637bf9d4926b36317da40a155628b223c712edd39e02b604ce624ee"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2de7fd7ff8c2501830078ee57354d19b79a941139c916561a47d4c4dac0e95c5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7c6ec50496fbfa1956bea7df0daa4bd4bd5ba5f0a892541cd81eafcbc3b2a052"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "477bd939ab8bc5c3dd620046b991095f7d937accc9a65a234b76e308e7301fd0"
    sha256 cellar: :any,                 arm64_linux:       "ecc31894c658342a53aaae482db671a0f819d0babe81ca816fb8c9e43017974d"
    sha256 cellar: :any,                 x86_64_linux:      "5f714aaf51389587dc8226b107ff98e15135337054df40380e9392cf28046bc2"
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
