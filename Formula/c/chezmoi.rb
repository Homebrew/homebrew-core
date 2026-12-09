class Chezmoi < Formula
  desc "Manage your dotfiles across multiple diverse machines, securely"
  homepage "https://chezmoi.io/"
  url "https://github.com/twpayne/chezmoi/releases/download/v2.75.0/chezmoi-2.75.0.tar.gz"
  sha256 "3ff7118bb99753186d2c56d30eb2dbdf23698f8c688f66bb53f57b708b2d89a2"
  license "MIT"
  head "https://github.com/twpayne/chezmoi.git", branch: "master"

  # Upstream uses GitHub releases to indicate that a version is released,
  # so the `GithubLatest` strategy is necessary.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "f326d0f93f8c51e13fa96ae675caed09e221a3486e876eb1f423b152bfb42990"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cb443a2e2524dfa7b74ba347c926117360c396439e99c5b9df3311ec6cccbc9f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5d94f78a4a41b7cee3b58b7445c85daa5b719436e84fc6775c7eb59c1d80c11c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "78a28345d2f94c0bc086cb9544ebed2d861db8bb50cf0bb4f68042eac15937d3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2fec282fb4991a67ff71389858c4c5d56738629cd43b766ce1c9abed3fc5459d"
    sha256 cellar: :any,                 x86_64_linux:      "042153f2f8514357528299e7aa02c193788dbcff31b9b542a8ec1a7f72fb992d"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser)

    bash_completion.install "completions/chezmoi-completion.bash" => "chezmoi"
    fish_completion.install "completions/chezmoi.fish"
    zsh_completion.install "completions/chezmoi.zsh" => "_chezmoi"
  end

  test do
    # test version to ensure that version number is embedded in binary
    output = shell_output("#{bin}/chezmoi --version")
    assert_match "version v#{version}", output
    assert_match "built by #{tap.user}", output

    system bin/"chezmoi", "init"
    assert_path_exists testpath/".local/share/chezmoi"
  end
end
