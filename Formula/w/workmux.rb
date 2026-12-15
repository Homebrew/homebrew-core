class Workmux < Formula
  desc "Git worktrees + tmux windows for zero-friction parallel dev"
  homepage "https://workmux.raine.dev"
  url "https://github.com/raine/workmux/archive/refs/tags/v0.1.288.tar.gz"
  sha256 "1152c93299f8c34e56a1d10a99ebf2b68ebd4d42379bd5af4eadc7cae1ecede4"
  license "MIT"

  bottle do
    manifest_sha256 "072c262fde397e7d6206af2a1db0aede058424aa7961f3ff84c7e2a8c7aab47e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c6eb16ee719e088aa237137c33dc3e5cdb68cc469dd3424031ebc5bc0c9a89cf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8c595c06764bf36109f95dd69fee9c34dfa3edb2f44a032824bbbec04dea5484"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0500ec800766a00e242fb30bfa141b2a031aae225463b3e89aeaabab28ca7047"
    sha256 cellar: :any,                 arm64_linux:       "ee9579b5c4ad15d1d381b277b21515da0c5ae54cd019947620e4a7ad656ec6c7"
    sha256 cellar: :any,                 x86_64_linux:      "1059fb36a436dbb1c65731d2664da06ec13aac1e2095968785354f2050b7e29e"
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
