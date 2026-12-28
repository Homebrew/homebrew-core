class Revdiff < Formula
  desc "TUI for reviewing diffs, files, and documents with inline annotations"
  homepage "https://revdiff.com"
  url "https://github.com/umputun/revdiff/archive/refs/tags/v1.16.0.tar.gz"
  sha256 "129cdc6630785e499d917e2e91c80b87a0b72c538f65cd539ce29ad90069f210"
  license "MIT"
  head "https://github.com/umputun/revdiff.git", branch: "master"

  bottle do
    manifest_sha256 "268e8fa89d3e0d4e4772534f9b09ff285e4e715997c904045502956d37729b62"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "61675160a395de11c31b5f801959a4fb1866feec37f9b8561411a3265e1ee420"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "61675160a395de11c31b5f801959a4fb1866feec37f9b8561411a3265e1ee420"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "61675160a395de11c31b5f801959a4fb1866feec37f9b8561411a3265e1ee420"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "04d126948f5a3e3d2997cca09c95673057923f4f4d74500bd079f687093e6a9c"
    sha256 cellar: :any,                 x86_64_linux:      "2e49928fd5f610c2d73ce382f6d2e5afba6b658d2e964dd7fb9eaeed1613456b"
  end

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
