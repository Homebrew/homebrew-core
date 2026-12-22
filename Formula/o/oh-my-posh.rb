class OhMyPosh < Formula
  desc "Prompt theme engine for any shell"
  homepage "https://ohmyposh.dev"
  url "https://github.com/JanDeDobbeleer/oh-my-posh/archive/refs/tags/v33.4.4.tar.gz"
  sha256 "7b1d1d32d0813a8f5dbd53aac584b9aac153bc06cf53c927ce6d7410174d3646"
  license "MIT"
  head "https://github.com/JanDeDobbeleer/oh-my-posh.git", branch: "main"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "8cc68e3bcc40e25438b66e9317f0920dba7daae109efe707eeb342b77c7667ff"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9848bf712796e5611b77fb8c6feb2d7f78ee106e87bec5c981ac0e9599799424"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "32e64cd414dfc3e1ad560556c568151163e6969a053416766199337df1e590c5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f28e3b8a1f8ef935c3539771b3b3809bb1a9555dc17cc8e05b23ca6edc5ee385"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a9e43a7cdb70e03482ddcd191b0cc43158938c70164ac4c316595074e6589878"
    sha256 cellar: :any,                 x86_64_linux:      "ddcb647a4f7e49d4daf9498925eb1e80b43c8774f77e9dcd28d7a9b117e31c17"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download", "-C", "src"
  end

  def install
    ldflags = %W[
      -X github.com/jandedobbeleer/oh-my-posh/src/build.Version=#{version}
      -X github.com/jandedobbeleer/oh-my-posh/src/build.Date=#{time.iso8601}
    ]

    cd "src" do
      system "go", "build", *std_go_args(ldflags:)
    end

    prefix.install "themes"
    pkgshare.install_symlink prefix/"themes"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/oh-my-posh version")
    output = shell_output("#{bin}/oh-my-posh init bash")
    assert_match(%r{.cache/oh-my-posh/init\.\d+\.sh}, output)
  end
end
