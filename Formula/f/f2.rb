class F2 < Formula
  desc "Command-line batch renaming tool"
  homepage "https://f2.freshman.tech"
  url "https://github.com/ayoisaiah/f2/archive/refs/tags/v2.3.1.tar.gz"
  sha256 "72544c0377a5ed99dccc9e70e235b076815fe0796df8847076eac76b71a495e0"
  license "MIT"
  head "https://github.com/ayoisaiah/f2.git", branch: "master"

  # Upstream may add/remove tags before releasing a version, so we check
  # GitHub releases instead of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "049a85ce6ae9a2598c18a29e49c59839a21942c59b49823d55820133f1e02114"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e5bbaa61dc756c73bb82389655dd526e208a80952674d58a20d9349b183a9cc9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e5bbaa61dc756c73bb82389655dd526e208a80952674d58a20d9349b183a9cc9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e5bbaa61dc756c73bb82389655dd526e208a80952674d58a20d9349b183a9cc9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f68aa050e41801ef32f3b8d8afc20af00071753fcb11ae03b10a3ca69b621e65"
    sha256 cellar: :any,                 x86_64_linux:      "333c640799a8d63e057c51002432fd39a37b47424547e0c52ff256f023475d15"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/f2"

    bash_completion.install "scripts/completions/f2.bash" => "f2"
    fish_completion.install "scripts/completions/f2.fish"
    zsh_completion.install "scripts/completions/f2.zsh" => "_f2"
  end

  test do
    touch "test1-foo.foo"
    touch "test2-foo.foo"
    system bin/"f2", "-s", "-f", ".foo", "-r", ".bar", "-x"
    assert_path_exists testpath/"test1-foo.bar"
    assert_path_exists testpath/"test2-foo.bar"
    refute_path_exists testpath/"test1-foo.foo"
    refute_path_exists testpath/"test2-foo.foo"
  end
end
