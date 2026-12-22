class Revdiff < Formula
  desc "TUI for reviewing diffs, files, and documents with inline annotations"
  homepage "https://revdiff.com"
  url "https://github.com/umputun/revdiff/archive/refs/tags/v1.15.0.tar.gz"
  sha256 "a323592873d1e177fdae12b4f8750dacc5242dc4b584ec46580bc1bd1681f531"
  license "MIT"
  head "https://github.com/umputun/revdiff.git", branch: "master"

  bottle do
    manifest_sha256 "a885dd0fd8a08ab6a29616e244303e13f1ab741c64006705825613632e4a577c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6dfcb482fa288758de0f49e2a71f98d1d8dc3139382c8bf6731b3e0830f6fd87"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6dfcb482fa288758de0f49e2a71f98d1d8dc3139382c8bf6731b3e0830f6fd87"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6dfcb482fa288758de0f49e2a71f98d1d8dc3139382c8bf6731b3e0830f6fd87"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b64485c74f79d1089c51271d3e677011473400d87a088c94621cf883da9358ca"
    sha256 cellar: :any,                 x86_64_linux:      "b860cbb02e41dfb45c7f17a20ef37ec5e6580e9d984aae097e8b846ac21ddac2"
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
