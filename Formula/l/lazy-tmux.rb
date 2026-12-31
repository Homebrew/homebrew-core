class LazyTmux < Formula
  desc "Save all your tmux sessions and lazy restore them"
  homepage "https://lazy-tmux.xyz"
  url "https://github.com/alchemmist/lazy-tmux/archive/refs/tags/v0.3.11.tar.gz"
  sha256 "3481ee489c9211e5078a9ce85c4524223eee0c558071875b21d11bf401f7cdca"
  license "MIT"

  bottle do
    manifest_sha256 "fa2c7acf3700c7d1215223f49cb6d71c6672e4a8f56ac57a55ca4b4224b4c6ef"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "afa285166eed5a1bcc92ec5dfcad743eee56df1a61d8fcf0510033f5019c12a3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "afa285166eed5a1bcc92ec5dfcad743eee56df1a61d8fcf0510033f5019c12a3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "afa285166eed5a1bcc92ec5dfcad743eee56df1a61d8fcf0510033f5019c12a3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e29578d8cd2bbb066f2f6f277cc69377d3100eaa714981212a410081002d83c1"
    sha256 cellar: :any,                 x86_64_linux:      "c2556754e2cfffb8412b532b634914414b7677ec24cd46ed9af0abc873167416"
  end

  depends_on "go" => :build

  depends_on "tmux"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/lazy-tmux"
  end

  test do
    config = testpath/"lazy-tmux.toml"
    ENV["LAZY_TMUX_CONFIG"] = config
    system bin/"lazy-tmux", "config", "gen"
    assert_match "# config source: #{config}\n", shell_output("#{bin}/lazy-tmux config show")
  end
end
