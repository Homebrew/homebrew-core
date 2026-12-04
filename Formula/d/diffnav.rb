class Diffnav < Formula
  desc "Git diff pager based on delta but with a file tree"
  homepage "https://github.com/dlvhdr/diffnav"
  url "https://github.com/dlvhdr/diffnav/archive/refs/tags/v0.14.0.tar.gz"
  sha256 "a9e707b20be3b3d96a98cb9de018e181906cdbd4fe46de806b626368ca0ebfa2"
  license "MIT"
  head "https://github.com/dlvhdr/diffnav.git", branch: "main"

  bottle do
    manifest_sha256 "c82f522d4a6ca3d9c1948396033912bae08585b5c51fc6041f99a7258e11bbb2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fd4e062db88b08f765900f9a0f1a5c905faa60ada414fb39f855ecfeb1ab9d2b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fd4e062db88b08f765900f9a0f1a5c905faa60ada414fb39f855ecfeb1ab9d2b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fd4e062db88b08f765900f9a0f1a5c905faa60ada414fb39f855ecfeb1ab9d2b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1902aa6c3b0fdcef0fa685be0cbeaf8a674b002178e56942662c2a24364ab97b"
    sha256 cellar: :any,                 x86_64_linux:      "884d05d72860ad534997b46836f3917f77df17c7c1603971d2d1cf99ae08ff36"
  end

  depends_on "go" => :build
  depends_on "git-delta"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
    generate_completions_from_executable(bin/"diffnav", shell_parameter_format: :cobra)
  end

  test do
    assert_match(/No (diff|input provided), exiting/, shell_output("#{bin}/diffnav 2>&1"))

    system "git", "init", "--initial-branch=main"
    (testpath/"test.txt").write("Hello, Homebrew!")
    system "git", "add", "test.txt"
    system "git", "commit", "-m", "Initial commit"
    (testpath/"test.txt").append_lines("Hello, diffnav!")

    require "pty"
    begin
      r, w, pid = PTY.spawn("git diff | #{bin}/diffnav")
      r.winsize = [80, 43]
      sleep 1
      w.write "q"
      assert_match "test.txt", r.read
    rescue Errno::EIO
      # GNU/Linux raises EIO when read is done on closed pty
    ensure
      Process.kill("TERM", pid) unless pid.nil?
    end
  end
end
