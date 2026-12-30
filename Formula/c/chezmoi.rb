class Chezmoi < Formula
  desc "Manage your dotfiles across multiple diverse machines, securely"
  homepage "https://chezmoi.io/"
  url "https://github.com/twpayne/chezmoi/releases/download/v2.75.1/chezmoi-2.75.1.tar.gz"
  sha256 "9a7143f0ee47c2d2b5456e0d27de4a8d2d58a66dae6f06732667c3873b5cfb6a"
  license "MIT"
  head "https://github.com/twpayne/chezmoi.git", branch: "master"

  # Upstream uses GitHub releases to indicate that a version is released,
  # so the `GithubLatest` strategy is necessary.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "252d688962ffa9b886eb3446adda7ee512fb9d333ccaa875b14a6513680dfb6c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7259529de469be23fdeb78afe0b995251c69407782677616ba79f9f9bf5c3b2a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3b6a6277fde07501026e7ddeb953ddeea096ac2a8be778109e6ea58ef9546002"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e6aab0df931243df7e9b59a41dff0c3e27d2602cd25f10f9dc2ae8cf5041e43e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c8264868ddcd0de16d147368ad643eee17710042df4fb1470104934aaee03107"
    sha256 cellar: :any,                 x86_64_linux:      "d42f6a4a260924406efeef52ac7862ba9d7dbe61263eb217f49ae770f6452fe3"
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
