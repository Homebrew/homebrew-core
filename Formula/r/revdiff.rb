class Revdiff < Formula
  desc "TUI for reviewing diffs, files, and documents with inline annotations"
  homepage "https://revdiff.com"
  url "https://github.com/umputun/revdiff/archive/refs/tags/v1.15.0.tar.gz"
  sha256 "a323592873d1e177fdae12b4f8750dacc5242dc4b584ec46580bc1bd1681f531"
  license "MIT"
  head "https://github.com/umputun/revdiff.git", branch: "master"

  depends_on "go" => :build

  deny_network_access!

  def install
    ldflags = "-X main.revision=v#{version}" if build.stable?
    system "go", "build", "-mod=vendor", *std_go_args(ldflags:), "./app/revdiff"

    bash_completion.install "completions/revdiff.bash" => "revdiff"
    zsh_completion.install "completions/revdiff.zsh" => "_revdiff"
    fish_completion.install "completions/revdiff.fish"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/revdiff --version") if build.stable?

    (testpath/"old.txt").write "a\nb\n"
    (testpath/"new.txt").write "a\nc\n"

    require "pty"
    args = %w[
      --compare-old=old.txt
      --compare-new=new.txt
      --start-at-change
      --output=review.md
    ]
    PTY.spawn(bin/"revdiff", *args) do |r, w, pid|
      sleep 1
      w.write "a" # annotate the first changed line
      sleep 1
      w.write "rename b to c\r"
      sleep 1
      w.write "q"
      r.read
    rescue Errno::EIO
      # GNU/Linux raises EIO when read is done on closed pty
    ensure
      Process.wait(pid)
    end
    assert_equal "## new.txt:2 (-)\nrename b to c\n", (testpath/"review.md").read
  end
end
