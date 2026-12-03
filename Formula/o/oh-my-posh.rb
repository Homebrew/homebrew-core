class OhMyPosh < Formula
  desc "Prompt theme engine for any shell"
  homepage "https://ohmyposh.dev"
  url "https://github.com/JanDeDobbeleer/oh-my-posh/archive/refs/tags/v33.4.2.tar.gz"
  sha256 "a9eb658527d143390c370dd7191d1043815ffba0e52c28b316d5899c719e17ef"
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
    manifest_sha256 "9275e5bebeadeaeabe98adc194b77a79e821d2543cd8f00a2c1167b2abc5e7c5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8dfcced5f66a0564beead3958a79cf1d6fde58b7620d459ca2c9d6eb1a1c1c8e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "40522bc8f65a70197a7eb279308b4cd84b525b081fd17684e7861d197c8c2c74"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "81c365654569e525443a603058083b5803c5136ca071da4459be0fc36ddca644"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "dc2285978b13c42d4b3fb1ac16656e306ec35fe1f03b2142cc7440ca44d67cc8"
    sha256 cellar: :any,                 x86_64_linux:      "8a5c0d8d7c0dc746c4f4b7eec84c4c2171f7025c0016b70ef40f9bbaa8667ae0"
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
