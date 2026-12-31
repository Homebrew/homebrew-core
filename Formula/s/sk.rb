class Sk < Formula
  desc "Fuzzy Finder in rust!"
  homepage "https://github.com/skim-rs/skim"
  url "https://github.com/skim-rs/skim/archive/refs/tags/v6.0.0.tar.gz"
  sha256 "36db89c1689bfe2dfc328a8d3b895e5718387b0e12dd0ba6525945cba1f2eb6d"
  license "MIT"
  head "https://github.com/skim-rs/skim.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "0f476ff713b1eec577b56c88b6236f86a858991d7d00b1d50ae92d1699dd3dfe"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5d2b48710145bfe877e6b06c727503e54b743c30529ff11db8fe9d31f1036bdd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f156cdc604d898f10b83c8fa100d5f92c61f6c31a54e21a01e56f5ce4f3a4efe"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "35f4e671755cb830b56008e470fc1616988a2fb77b1c75f0bde68dbaef0789e9"
    sha256 cellar: :any,                 arm64_linux:       "43b35c0e957e1f4dfd1c2fc6da5c8ad4f05a3a13f3ceffc9ab08fdcbaf5ca752"
    sha256 cellar: :any,                 x86_64_linux:      "834a7101076347faa2d7751863f946f1669cb5046973ae75eeedc1c4a518d22c"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"sk", "--shell")
    bash_completion.install "shell/key-bindings.bash"
    fish_completion.install "shell/key-bindings.fish" => "skim.fish"
    zsh_completion.install "shell/key-bindings.zsh"
    man1.install buildpath.glob("man/man1/*.1")
  end

  test do
    assert_match(/.*world/, pipe_output("#{bin}/sk -f wld", "hello\nworld"))
  end
end
