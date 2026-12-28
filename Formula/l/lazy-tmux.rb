class LazyTmux < Formula
  desc "Save all your tmux sessions and lazy restore them"
  homepage "https://lazy-tmux.xyz"
  url "https://github.com/alchemmist/lazy-tmux/archive/refs/tags/v0.3.10.tar.gz"
  sha256 "7d1314b82762dad5bac60b30e679e5dfe642f3ec8f026b7ac6ef33df2d94b0d5"
  license "MIT"

  bottle do
    manifest_sha256 "6a4c22d8d59929b225b8d09513d1a8e0406572d5f086295bc369bee9363d185d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "00d9d5f80be3ec8f97a148bc5da603522973b0a3efa1e5410113c44ef63359c7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "00d9d5f80be3ec8f97a148bc5da603522973b0a3efa1e5410113c44ef63359c7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "00d9d5f80be3ec8f97a148bc5da603522973b0a3efa1e5410113c44ef63359c7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "79817b968b6bd3f57d3e60ae9cece204282f0dbbb60704059d39ca6d9275ec21"
    sha256 cellar: :any,                 x86_64_linux:      "3cdd2c692566a51defacbf02330f09d43c49e55e5c8eff4134ec6e41788b3713"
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
