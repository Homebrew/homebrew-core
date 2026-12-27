class LazyTmux < Formula
  desc "Save all your tmux sessions and lazy restore them"
  homepage "https://lazy-tmux.xyz"
  url "https://github.com/alchemmist/lazy-tmux/archive/refs/tags/v0.3.9.tar.gz"
  sha256 "01f095d2f6f431049f240fd7c6402ce95f49cfc3dfa7a994b9f46949a612e200"
  license "MIT"

  bottle do
    manifest_sha256 "315b54ecbabf3ff37653606b800be7bbc8409dabc6683f7570a15180a5c3d459"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "10444b17ca0c8764f2807b84d549e52bd732a6cff09e012c6c22c8ad011830f9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "10444b17ca0c8764f2807b84d549e52bd732a6cff09e012c6c22c8ad011830f9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "10444b17ca0c8764f2807b84d549e52bd732a6cff09e012c6c22c8ad011830f9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a19f60424596720d70d71b2c9f5e6467b974e2f4adf771cb8f86e4a5b0a2624d"
    sha256 cellar: :any,                 x86_64_linux:      "20fff844c81af148b8a70ffa93cc7a14074d6081602acbc64a24df7bcfe71cf5"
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
